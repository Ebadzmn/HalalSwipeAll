import crypto from 'crypto';
import jwt from 'jsonwebtoken';
import { User, Profile } from '../../database/models';
import { sendEmail, maskEmail } from '../../common/utils/email.util';
import { env } from '../../config/env.config';
import { PasswordUtil } from '../../common/utils/password.util';
import { JwtUtil } from '../../common/utils/jwt.util';
import { BadRequestError } from '../../common/errors/bad-request.error';
import { UnauthorizedError } from '../../common/errors/unauthorized.error';
import { ErrorCodes } from '../../common/constants/error-codes';
import { RegisterDto, LoginDto, AuthResult, AuthTokens } from './auth.interface';

export class AuthService {
  async register(data: RegisterDto): Promise<AuthResult> {
    const existingUser = await User.findOne({
      $or: [
        { email: data.email.toLowerCase() },
        ...(data.phoneNumber ? [{ phoneNumber: data.phoneNumber }] : []),
      ],
    });

    if (existingUser) {
      throw new BadRequestError('User with this email or phone already exists', ErrorCodes.USER_ALREADY_EXISTS);
    }

    const passwordHash = await PasswordUtil.hash(data.password);

    const safeRole = data.role === 'WALI' ? 'WALI' : 'USER';

    const user = await User.create({
      email: data.email.toLowerCase(),
      phoneNumber: data.phoneNumber,
      passwordHash,
      role: safeRole,
    });

    if (safeRole === 'USER') {
      let gender: 'MALE' | 'FEMALE' = 'MALE';
      if (data.gender) {
        gender = (data.gender === 'Sister' || data.gender === 'FEMALE') ? 'FEMALE' : 'MALE';
      }

      await Profile.create({
        userId: user._id,
        fullName: data.fullName,
        gender,
        dateOfBirth: data.dateOfBirth ? new Date(data.dateOfBirth) : new Date('2000-01-01'),
        city: 'Not Set',
        country: 'Not Set',
        wizardStepCompleted: 0,
        isCompleted: false,
      });
    }

    const tokenPayload = { id: user._id.toString(), email: user.email, role: user.role };
    const accessToken = JwtUtil.generateAccessToken(tokenPayload);
    const refreshToken = JwtUtil.generateRefreshToken(tokenPayload);

    user.refreshToken = refreshToken;
    await user.save();

    return {
      user: {
        id: user._id.toString(),
        email: user.email,
        role: user.role,
        isVerified: user.isVerified,
        hasProfile: true,
      },
      tokens: { accessToken, refreshToken },
    };
  }

  async login(data: LoginDto): Promise<AuthResult> {
    const user = await User.findOne({ email: data.email.toLowerCase() });

    if (!user) {
      throw new UnauthorizedError('Invalid email or password', ErrorCodes.INVALID_CREDENTIALS);
    }

    const isPasswordValid = await PasswordUtil.verify(user.passwordHash, data.password);
    if (!isPasswordValid) {
      throw new UnauthorizedError('Invalid email or password', ErrorCodes.INVALID_CREDENTIALS);
    }

    const profile = await Profile.findOne({ userId: user._id });

    const tokenPayload = { id: user._id.toString(), email: user.email, role: user.role };
    const accessToken = JwtUtil.generateAccessToken(tokenPayload);
    const refreshToken = JwtUtil.generateRefreshToken(tokenPayload);

    user.refreshToken = refreshToken;
    await user.save();

    const isProfileCompleted = Boolean(
      profile && (
        profile.isCompleted === true ||
        (profile.wizardStepCompleted && profile.wizardStepCompleted >= 6) ||
        (profile.completedSteps && profile.completedSteps.length >= 5) ||
        (profile.photos && profile.photos.length > 0 && profile.gender && profile.profession)
      )
    );

    if (profile && isProfileCompleted && !profile.isCompleted) {
      profile.isCompleted = true;
      if (!profile.wizardStepCompleted || profile.wizardStepCompleted < 6) {
        profile.wizardStepCompleted = 6;
      }
      await profile.save();
    }

    return {
      user: {
        id: user._id.toString(),
        email: user.email,
        role: user.role,
        isVerified: user.isVerified,
        hasProfile: isProfileCompleted,
        isProfileCompleted,
        wizardStepCompleted: profile?.wizardStepCompleted || (isProfileCompleted ? 6 : 0),
        verificationStatus: profile?.verificationStatus || 'UNVERIFIED',
      },
      tokens: { accessToken, refreshToken },
    };
  }

  async refreshToken(token: string): Promise<AuthTokens> {
    try {
      const decoded = JwtUtil.verifyRefreshToken(token);
      const user = await User.findById(decoded.id);

      if (!user || user.refreshToken !== token) {
        throw new UnauthorizedError('Invalid refresh token', ErrorCodes.INVALID_TOKEN);
      }

      const tokenPayload = { id: user._id.toString(), email: user.email, role: user.role };
      const newAccessToken = JwtUtil.generateAccessToken(tokenPayload);
      const newRefreshToken = JwtUtil.generateRefreshToken(tokenPayload);

      user.refreshToken = newRefreshToken;
      await user.save();

      return { accessToken: newAccessToken, refreshToken: newRefreshToken };
    } catch {
      throw new UnauthorizedError('Invalid or expired refresh token', ErrorCodes.INVALID_TOKEN);
    }
  }

  async logout(userId: string): Promise<void> {
    await User.findByIdAndUpdate(userId, { refreshToken: null });
  }

  // ================= PASSWORD RESET (EMAIL OTP) =================
  private static readonly OTP_TTL_MS = 10 * 60 * 1000;
  private static readonly OTP_RESEND_COOLDOWN_MS = 60 * 1000;
  private static readonly OTP_MAX_ATTEMPTS = 5;

  private hashOtp(email: string, otp: string): string {
    return crypto.createHmac('sha256', env.JWT_ACCESS_SECRET).update(`${email}:${otp}`).digest('hex');
  }

  /**
   * Sends a 6-digit OTP to the account's email. Always returns the same shape
   * (masked email) whether or not the account exists, to avoid account enumeration.
   */
  async forgotPassword(emailInput: string): Promise<{ maskedEmail: string; expiresInSeconds: number }> {
    const email = emailInput.toLowerCase().trim();
    const result = { maskedEmail: maskEmail(email), expiresInSeconds: AuthService.OTP_TTL_MS / 1000 };

    const user = await User.findOne({ email });
    if (!user) return result;

    if (user.resetOtpSentAt && Date.now() - user.resetOtpSentAt.getTime() < AuthService.OTP_RESEND_COOLDOWN_MS) {
      throw new BadRequestError('Please wait a minute before requesting another code', ErrorCodes.INVALID_OTP);
    }

    const otp = crypto.randomInt(0, 1_000_000).toString().padStart(6, '0');
    user.resetOtpHash = this.hashOtp(email, otp);
    user.resetOtpExpiresAt = new Date(Date.now() + AuthService.OTP_TTL_MS);
    user.resetOtpAttempts = 0;
    user.resetOtpSentAt = new Date();
    await user.save();

    const text = `Your HalalSwipe password reset code is ${otp}. It expires in 10 minutes. If you did not request this, you can ignore this email.`;
    await sendEmail({
      to: email,
      subject: 'Your HalalSwipe password reset code',
      text,
      html: `<div style="font-family:Arial,sans-serif;max-width:420px;margin:auto">
        <h2 style="color:#7b1030">HalalSwipe</h2>
        <p>Use this code to reset your password:</p>
        <p style="font-size:32px;letter-spacing:8px;font-weight:bold">${otp}</p>
        <p>It expires in 10 minutes. If you did not request this, you can safely ignore this email.</p>
      </div>`,
    });

    return result;
  }

  /** Verifies the OTP and returns a short-lived token that authorises one password reset. */
  async verifyResetOtp(emailInput: string, otp: string): Promise<{ resetToken: string }> {
    const email = emailInput.toLowerCase().trim();
    const invalid = () => new BadRequestError('Invalid or expired code', ErrorCodes.INVALID_OTP);

    const user = await User.findOne({ email }).select('+resetOtpHash');
    if (!user || !user.resetOtpHash || !user.resetOtpExpiresAt) throw invalid();

    if (user.resetOtpExpiresAt.getTime() < Date.now() || (user.resetOtpAttempts ?? 0) >= AuthService.OTP_MAX_ATTEMPTS) {
      user.resetOtpHash = undefined;
      user.resetOtpExpiresAt = undefined;
      await user.save();
      throw invalid();
    }

    const expected = Buffer.from(user.resetOtpHash);
    const actual = Buffer.from(this.hashOtp(email, otp));
    const ok = expected.length === actual.length && crypto.timingSafeEqual(expected, actual);
    if (!ok) {
      user.resetOtpAttempts = (user.resetOtpAttempts ?? 0) + 1;
      await user.save();
      throw invalid();
    }

    // OTP is single-use: consume it now, hand out a 10-minute reset token
    user.resetOtpHash = undefined;
    user.resetOtpExpiresAt = undefined;
    user.resetOtpAttempts = 0;
    await user.save();

    const resetToken = jwt.sign({ id: user._id.toString(), purpose: 'PASSWORD_RESET', v: user.passwordHash.slice(-12) }, env.JWT_ACCESS_SECRET, {
      expiresIn: 600,
    });
    return { resetToken };
  }

  async resetPassword(resetToken: string, newPassword: string): Promise<void> {
    let decoded: any;
    try {
      decoded = jwt.verify(resetToken, env.JWT_ACCESS_SECRET);
    } catch {
      throw new BadRequestError('Reset session expired. Please request a new code.', ErrorCodes.INVALID_TOKEN);
    }
    if (decoded?.purpose !== 'PASSWORD_RESET') {
      throw new BadRequestError('Invalid reset token', ErrorCodes.INVALID_TOKEN);
    }

    const user = await User.findById(decoded.id);
    // `v` ties the token to the current password hash, so it works only once
    if (!user || user.passwordHash.slice(-12) !== decoded.v) {
      throw new BadRequestError('Reset session expired. Please request a new code.', ErrorCodes.INVALID_TOKEN);
    }

    user.passwordHash = await PasswordUtil.hash(newPassword);
    user.refreshToken = undefined; // sign out all existing sessions
    await user.save();
  }
}
