import { User, Profile } from '../../database/models';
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
}
