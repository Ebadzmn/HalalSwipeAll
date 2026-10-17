import { Response } from 'express';
import { ProfileService } from './profile.service';
import { AuthenticatedRequest } from '../../common/interfaces/authenticated-request.interface';
import { ResponseBuilder } from '../../common/utils/response-builder';

const profileService = new ProfileService();

export class ProfileController {
  static getProfile = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    const profile = await profileService.getProfile(req.user!.id);
    ResponseBuilder.success(res, profile, 'Profile details retrieved');
  };

  static getProfileById = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    const profile = await profileService.getProfileByIdOrUserId(req.params.id);
    ResponseBuilder.success(res, profile, 'User profile details retrieved');
  };

  static updateBasicInfo = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    const updated = await profileService.updateBasicInfo(req.user!.id, req.body);
    ResponseBuilder.success(res, updated, 'Basic info updated successfully');
  };

  static updateLifestyle = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    const updated = await profileService.updateLifestyle(req.user!.id, req.body);
    ResponseBuilder.success(res, updated, 'Lifestyle & values updated successfully');
  };

  static updateDeen = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    const updated = await profileService.updateDeen(req.user!.id, req.body);
    ResponseBuilder.success(res, updated, 'Deen & practice updated successfully');
  };

  static updateIntentions = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    const updated = await profileService.updateIntentions(req.user!.id, req.body);
    ResponseBuilder.success(res, updated, 'Intentions updated successfully');
  };

  static updateDealbreakers = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    const updated = await profileService.updateDealbreakers(req.user!.id, req.body);
    ResponseBuilder.success(res, updated, 'Dealbreakers updated successfully');
  };

  static verifyProfile = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    const updated = await profileService.verifyProfile(req.user!.id, req.body);
    ResponseBuilder.success(res, updated, 'Verification details submitted successfully');
  };

  static completeSetup = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    const updated = await profileService.completeSetup(req.user!.id);
    ResponseBuilder.success(res, updated, 'Profile setup completed successfully');
  };

  static submitVerification = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    const updated = await profileService.submitVerification(req.user!.id, req.body);
    ResponseBuilder.success(res, updated, 'Verification documents submitted for review');
  };

  static getVerificationStatus = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    const status = await profileService.getVerificationStatus(req.user!.id);
    ResponseBuilder.success(res, status, 'Verification status retrieved');
  };

  static updatePrivacy = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    const updated = await profileService.updatePrivacy(req.user!.id, req.body);
    ResponseBuilder.success(res, updated, 'Privacy settings updated successfully');
  };

  static updateWizard = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    const updated = await profileService.updateWizardStep(req.user!.id, req.body);
    ResponseBuilder.success(res, updated, 'Profile setup updated successfully');
  };
}
