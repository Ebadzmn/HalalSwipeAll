import { Response } from 'express';
import { SafetyService } from './safety.service';
import { AuthenticatedRequest } from '../../common/interfaces/authenticated-request.interface';
import { ResponseBuilder } from '../../common/utils/response-builder';
import { HttpStatus } from '../../common/constants/http-status';

const safetyService = new SafetyService();

export class SafetyController {
  static reportUser = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    const { reportedId, reason, description, targetType, targetPostId, targetCommentId } = req.body;
    const report = await safetyService.reportUser(
      req.user!.id,
      reportedId,
      reason,
      description,
      targetType,
      targetPostId,
      targetCommentId,
    );
    ResponseBuilder.success(res, report, 'Report submitted successfully for moderation', HttpStatus.CREATED);
  };

  static blockUser = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    const { blockedId } = req.body;
    const block = await safetyService.blockUser(req.user!.id, blockedId);
    ResponseBuilder.success(res, block, 'User blocked successfully');
  };

  static unblockUser = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    const { blockedId } = req.params;
    await safetyService.unblockUser(req.user!.id, blockedId);
    ResponseBuilder.success(res, null, 'User unblocked successfully');
  };

  static getBlocked = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    const blockedList = await safetyService.getBlockedUsers(req.user!.id);
    ResponseBuilder.success(res, blockedList, 'Blocked users fetched');
  };
}
