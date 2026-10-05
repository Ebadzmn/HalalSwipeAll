import { ProfileRepository } from './profile.repository';
import { NotFoundError } from '../../common/errors/not-found.error';

const profileRepo = new ProfileRepository();

export class ProfileService {
  async getProfile(userId: string) {
    const profile = await profileRepo.findByUserId(userId);
    if (!profile) {
      throw new NotFoundError('Profile not found');
    }
    return profile;
  }

  async getProfileByIdOrUserId(idOrUserId: string) {
    const profile = await profileRepo.findByIdOrUserId(idOrUserId);
    if (!profile) {
      throw new NotFoundError('User profile not found');
    }
    return profile;
  }

  private mapGender(gender?: string): 'MALE' | 'FEMALE' | undefined {
    if (!gender) return undefined;
    if (gender === 'Sister' || gender === 'FEMALE') return 'FEMALE';
    return 'MALE';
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
    if (data.latitude !== undefined && data.longitude !== undefined) {
      updatePayload.locationGeo = {
        type: 'Point',
        coordinates: [Number(data.longitude), Number(data.latitude)],
      };
    }

    return profileRepo.updateByUserId(userId, updatePayload);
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

  async verifyProfile(userId: string, data: any) {
    const current = await this.getProfile(userId);
    const completedSteps = this.trackStep(current.completedSteps || [], 'verification');

    const updatePayload: any = {
      ...data,
      isSelfieVerified: true,
      completedSteps,
      wizardStepCompleted: Math.max(current.wizardStepCompleted, 6),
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

    return profileRepo.updateByUserId(userId, {
      ...updateData,
      wizardStepCompleted,
      isCompleted,
      ...(updateData.dateOfBirth || updateData.birthDate
        ? { dateOfBirth: new Date(updateData.dateOfBirth || updateData.birthDate) }
        : {}),
    });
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
    if (data.blurredPhotos !== undefined) {
      updatePayload.blurredPhotos = data.blurredPhotos;
    }
    if (data.isPhotoBlurred !== undefined) {
      updatePayload.blurredPhotos = data.isPhotoBlurred;
    }
    return profileRepo.updateByUserId(userId, updatePayload);
  }
}
