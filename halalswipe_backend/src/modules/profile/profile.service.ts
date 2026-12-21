import { ProfileRepository } from './profile.repository';
import { NotFoundError } from '../../common/errors/not-found.error';
import { BadRequestError } from '../../common/errors/bad-request.error';
import { User, Profile, Swipe, Match } from '../../database/models';
import { validateIdDocumentNumber } from './profile.validation';
import {
  calculateAge,
  formatProfileLocation,
  resolveLocationFields,
} from '../../common/utils/profile-fields';

const profileRepo = new ProfileRepository();

export class ProfileService {
  async getProfile(userId: string) {
    let profile = await profileRepo.findByUserId(userId);
    if (!profile) {
      const user = await User.findById(userId);
      if (user && user.role === 'USER') {
        profile = await Profile.create({
          userId: user._id,
          fullName: user.email ? user.email.split('@')[0] : 'User',
          gender: 'MALE',
          dateOfBirth: new Date('2000-01-01'),
          city: 'Not Set',
          country: 'Not Set',
          wizardStepCompleted: 0,
          isCompleted: false,
        });
      } else {
        throw new NotFoundError('Profile not found');
      }
    }
    return profile;
  }

  async getProfileByIdOrUserId(idOrUserId: string) {
    const profile = await profileRepo.findByIdOrUserId(idOrUserId);
    if (!profile) {
      throw new NotFoundError('User profile not found');
    }
    const owner = await User.findById(profile.userId).select('role').lean();
    if (owner && owner.role !== 'USER') {
      throw new NotFoundError('User profile not found');
    }
    return profile;
  }

  private mapGender(gender?: string): 'MALE' | 'FEMALE' | undefined {
    if (!gender) return undefined;
    if (gender === 'Sister' || gender === 'FEMALE') return 'FEMALE';
    return 'MALE';
  }

  /**
   * Purges any stale same-gender swipes or matches involving `userId` (e.g. if a Sister's
   * profile defaulted to 'MALE' at signup before she selected 'Sister' in Step 1).
   */
  private async cleanupSameGenderInteractions(userId: string, myGender: 'MALE' | 'FEMALE'): Promise<void> {
    const [swipes, matches] = await Promise.all([
      Swipe.find({ $or: [{ swiperId: userId }, { swipedId: userId }] }).select('_id swiperId swipedId').lean(),
      Match.find({ $or: [{ user1Id: userId }, { user2Id: userId }] }).select('_id user1Id user2Id').lean(),
    ]);

    const otherIds = new Set<string>();
    for (const s of swipes) {
      const other = s.swiperId.toString() === userId ? s.swipedId.toString() : s.swiperId.toString();
      otherIds.add(other);
    }
    for (const m of matches) {
      const other = m.user1Id.toString() === userId ? m.user2Id.toString() : m.user1Id.toString();
      otherIds.add(other);
    }
    if (otherIds.size === 0) return;

    const sameGenderProfiles = await Profile.find({
      userId: { $in: Array.from(otherIds) },
      gender: myGender,
    })
      .select('userId')
      .lean();
    const sameGenderUserIds = new Set(sameGenderProfiles.map((p) => p.userId.toString()));
    if (sameGenderUserIds.size === 0) return;

    const invalidSwipeIds = swipes
      .filter((s) => {
        const other = s.swiperId.toString() === userId ? s.swipedId.toString() : s.swiperId.toString();
        return sameGenderUserIds.has(other);
      })
      .map((s) => s._id);

    const invalidMatchIds = matches
      .filter((m) => {
        const other = m.user1Id.toString() === userId ? m.user2Id.toString() : m.user1Id.toString();
        return sameGenderUserIds.has(other);
      })
      .map((m) => m._id);

    await Promise.all([
      invalidSwipeIds.length > 0 ? Swipe.deleteMany({ _id: { $in: invalidSwipeIds } }) : Promise.resolve(),
      invalidMatchIds.length > 0 ? Match.deleteMany({ _id: { $in: invalidMatchIds } }) : Promise.resolve(),
    ]);
  }

  private trackStep(currentSteps: string[], newStep: string): string[] {
    const set = new Set(currentSteps || []);
    set.add(newStep);
    return Array.from(set);
  }

  async updateBasicInfo(userId: string, data: any) {
    const current = await this.getProfile(userId);
    const completedSteps = this.trackStep(current.completedSteps || [], 'basic_info');

    const updatePayload: any = {
      ...data,
      completedSteps,
      wizardStepCompleted: Math.max(current.wizardStepCompleted, 1),
    };

    if (data.gender) {
      updatePayload.gender = this.mapGender(data.gender);
    }
    if (data.birthDate || data.dateOfBirth) {
      updatePayload.dateOfBirth = new Date(data.birthDate || data.dateOfBirth);
    }
    if (data.isPhotoBlurred !== undefined) {
      updatePayload.blurredPhotos = data.isPhotoBlurred;
    }
    if (data.education) {
      updatePayload.educationLevel = data.education;
    }
    const locFields = resolveLocationFields(data);
    if (locFields.location) updatePayload.location = locFields.location;
    if (locFields.city) updatePayload.city = locFields.city;
    if (locFields.country) updatePayload.country = locFields.country;

    if (data.latitude !== undefined && data.longitude !== undefined) {
      updatePayload.locationGeo = {
        type: 'Point',
        coordinates: [Number(data.longitude), Number(data.latitude)],
      };
    }

    const updated = await profileRepo.updateByUserId(userId, updatePayload);
    if (updatePayload.gender) {
      await this.cleanupSameGenderInteractions(userId, updatePayload.gender);
    }
    return updated;
  }

  async updateLifestyle(userId: string, data: any) {
    const current = await this.getProfile(userId);
    const completedSteps = this.trackStep(current.completedSteps || [], 'lifestyle');

    const updatePayload: any = {
      ...data,
      completedSteps,
      wizardStepCompleted: Math.max(current.wizardStepCompleted, 2),
    };

    if (data.dietPreference) {
      updatePayload.eatsHalalStrictly = data.dietPreference === 'Strictly Halal';
    }
    if (data.smokePreference) {
      updatePayload.smokesOrDrinks = data.smokePreference !== 'Never';
    }

    return profileRepo.updateByUserId(userId, updatePayload);
  }

  async updateDeen(userId: string, data: any) {
    const current = await this.getProfile(userId);
    const completedSteps = this.trackStep(current.completedSteps || [], 'deen');

    const updatePayload: any = {
      ...data,
      completedSteps,
      wizardStepCompleted: Math.max(current.wizardStepCompleted, 3),
    };

    if (data.religiousPracticeLevel) {
      updatePayload.practicingLevel = data.religiousPracticeLevel;
    }

    return profileRepo.updateByUserId(userId, updatePayload);
  }

  async updateIntentions(userId: string, data: any) {
    const current = await this.getProfile(userId);
    const completedSteps = this.trackStep(current.completedSteps || [], 'intentions');

    return profileRepo.updateByUserId(userId, {
      ...data,
      completedSteps,
      wizardStepCompleted: Math.max(current.wizardStepCompleted, 4),
    });
  }

  async updateDealbreakers(userId: string, data: any) {
    const current = await this.getProfile(userId);
    const completedSteps = this.trackStep(current.completedSteps || [], 'dealbreakers');

    return profileRepo.updateByUserId(userId, {
      dealbreakers: data.dealbreakers || data.activeDealbreakers || [],
      completedSteps,
      wizardStepCompleted: Math.max(current.wizardStepCompleted, 5),
    });
  }

  async submitVerification(userId: string, data: any) {
    const current = await this.getProfile(userId);
    const completedSteps = this.trackStep(current.completedSteps || [], 'verification');

    const docType: 'DRIVERS_LICENSE' | 'PASSPORT' | 'STATE_ID' =
      data.idDocumentType || 'DRIVERS_LICENSE';
    const rawIdNumber = (data.idNumber || data.nidNumber || '').trim().toUpperCase();

    const idCheck = validateIdDocumentNumber(rawIdNumber, docType);
    if (!idCheck.valid) {
      throw new BadRequestError(idCheck.message || 'Invalid government ID number.');
    }

    // Prevent reusing the same ID number across another verified member account
    const duplicate = await Profile.findOne({
      userId: { $ne: current.userId },
      nidNumber: rawIdNumber,
      verificationStatus: 'APPROVED',
    }).lean();
    if (duplicate) {
      throw new BadRequestError('This ID number is already associated with another verified account.');
    }

    const frontImage = data.idFrontImage || data.nidFrontImage;
    const backImage = data.idBackImage || data.nidBackImage;

    const updatePayload: any = {
      verificationStatus: 'PENDING_REVIEW',
      verificationSubmittedAt: new Date(),
      rejectionReason: null,
      idDocumentType: docType,
      idIssuingCountry: data.idIssuingCountry || 'US',
      nidNumber: rawIdNumber,
      completedSteps,
      wizardStepCompleted: Math.max(current.wizardStepCompleted, 6),
      isCompleted: true,
    };

    if (frontImage) updatePayload.nidFrontImage = frontImage;
    if (docType === 'PASSPORT') {
      updatePayload.nidBackImage = backImage || undefined;
    } else if (backImage) {
      updatePayload.nidBackImage = backImage;
    }
    if (data.liveSelfieImage) updatePayload.liveSelfieImage = data.liveSelfieImage;
    if (data.waliName) updatePayload.waliName = data.waliName;
    if (data.waliRelationship || data.waliRelation) {
      updatePayload.waliRelationship = data.waliRelationship || data.waliRelation;
    }
    if (data.waliPhone) updatePayload.waliPhone = data.waliPhone;
    if (data.waliEmail) updatePayload.waliEmail = data.waliEmail;

    return profileRepo.updateByUserId(userId, updatePayload);
  }

  async getVerificationStatus(userId: string) {
    const profile = await this.getProfile(userId);
    return {
      verificationStatus: profile.verificationStatus || 'UNVERIFIED',
      isSelfieVerified: profile.isSelfieVerified || false,
      rejectionReason: profile.rejectionReason,
      verificationSubmittedAt: profile.verificationSubmittedAt,
      verificationReviewedAt: profile.verificationReviewedAt,
      idDocumentType: profile.idDocumentType || 'DRIVERS_LICENSE',
      idIssuingCountry: profile.idIssuingCountry || 'US',
      nidNumber: profile.nidNumber ? `***${profile.nidNumber.slice(-4)}` : undefined,
    };
  }

  async verifyProfile(userId: string, data: any) {
    const current = await this.getProfile(userId);
    const completedSteps = this.trackStep(current.completedSteps || [], 'verification');

    const updatePayload: any = {
      ...data,
      verificationStatus: 'PENDING_REVIEW',
      verificationSubmittedAt: new Date(),
      completedSteps,
      wizardStepCompleted: Math.max(current.wizardStepCompleted, 6),
      isCompleted: true,
    };

    if (data.waliRelation) {
      updatePayload.waliRelationship = data.waliRelation;
    }

    return profileRepo.updateByUserId(userId, updatePayload);
  }

  async completeSetup(userId: string) {
    const current = await this.getProfile(userId);
    return profileRepo.updateByUserId(userId, {
      isCompleted: true,
      wizardStepCompleted: 6,
    });
  }

  async updateWizardStep(userId: string, data: any) {
    const { step = 1, ...updateData } = data;
    const currentProfile = await this.getProfile(userId);

    const isCompleted = step === 6 ? true : currentProfile.isCompleted;
    const wizardStepCompleted = Math.max(currentProfile.wizardStepCompleted, step);

    if (updateData.gender) {
      updateData.gender = this.mapGender(updateData.gender);
    }
    if (updateData.isPhotoBlurred !== undefined) {
      updateData.blurredPhotos = updateData.isPhotoBlurred;
    }
    const locFields = resolveLocationFields(updateData);
    if (locFields.location) updateData.location = locFields.location;
    if (locFields.city) updateData.city = locFields.city;
    if (locFields.country) updateData.country = locFields.country;

    const updated = await profileRepo.updateByUserId(userId, {
      ...updateData,
      wizardStepCompleted,
      isCompleted,
      ...(updateData.dateOfBirth || updateData.birthDate
        ? { dateOfBirth: new Date(updateData.dateOfBirth || updateData.birthDate) }
        : {}),
    });
    if (updateData.gender) {
      await this.cleanupSameGenderInteractions(userId, updateData.gender);
    }
    return updated;
  }

  async updatePrivacy(userId: string, data: any) {
    await this.getProfile(userId);
    const updatePayload: any = {};
    if (data.isWaliSupervisionActive !== undefined) {
      updatePayload.isWaliSupervisionActive = data.isWaliSupervisionActive;
    }
    if (data.isIncognitoMode !== undefined) {
      updatePayload.isIncognitoMode = data.isIncognitoMode;
    }
    if (data.showInDiscovery !== undefined) {
      updatePayload.showInDiscovery = data.showInDiscovery;
    }
    if (data.showLastActive !== undefined) {
      updatePayload.showLastActive = data.showLastActive;
    }
    if (data.blurredPhotos !== undefined) {
      updatePayload.blurredPhotos = data.blurredPhotos;
    }
    if (data.isPhotoBlurred !== undefined) {
      updatePayload.blurredPhotos = data.isPhotoBlurred;
    }
    return profileRepo.updateByUserId(userId, updatePayload);
  }
}
