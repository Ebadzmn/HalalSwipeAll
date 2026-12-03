import { Response } from 'express';
import { AuthenticatedRequest } from '../../common/interfaces/authenticated-request.interface';
import { adminService } from './admin.service';
import { ResponseBuilder } from '../../common/utils/response-builder';
import { HttpStatus } from '../../common/constants/http-status';
import { BadRequestError } from '../../common/errors/bad-request.error';

export class AdminController {
  static getStats = async (_req: AuthenticatedRequest, res: Response): Promise<void> => {
    const stats = await adminService.getDashboardStats();
    ResponseBuilder.success(res, stats, 'Admin dashboard statistics retrieved');
  };

  static getPendingVerifications = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    const status = req.query.status as string | undefined;
    const list = await adminService.getPendingVerifications(status);
    ResponseBuilder.success(res, list, 'Verifications retrieved successfully');
  };

  static reviewVerification = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    const { userId } = req.params;
    const { decision, rejectionReason } = req.body;

    if (!['APPROVED', 'REJECTED'].includes(decision)) {
      throw new BadRequestError('Decision must be APPROVED or REJECTED');
    }

    const result = await adminService.reviewVerification(
      req.user!.id,
      userId,
      decision as 'APPROVED' | 'REJECTED',
      rejectionReason
    );

    ResponseBuilder.success(res, result, `User verification ${decision.toLowerCase()} successfully`);
  };

  static getUsers = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    const result = await adminService.getUsers(req.query);
    ResponseBuilder.success(res, result, 'Users retrieved successfully');
  };

  static getReports = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    const status = req.query.status as string;
    const reports = await adminService.getReports(status);
    ResponseBuilder.success(res, reports, 'Reports retrieved successfully');
  };

  static resolveReport = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    const { id } = req.params;
    const { status, actionTaken } = req.body;
    const report = await adminService.resolveReport(
      id,
      status || 'RESOLVED',
      req.user?.id,
      actionTaken,
    );
    ResponseBuilder.success(res, report, 'Report status updated');
  };

  static deleteUser = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    const { id } = req.params;
    const result = await adminService.deleteUser(req.user!.id, id);
    ResponseBuilder.success(res, result, 'User deleted successfully');
  };

  static deletePost = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    const { id } = req.params;
    const result = await adminService.deletePostAdmin(id);
    ResponseBuilder.success(res, result, 'Post deleted successfully');
  };

  static deleteComment = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    const { id } = req.params;
    const result = await adminService.deleteCommentAdmin(id);
    ResponseBuilder.success(res, result, 'Comment deleted successfully');
  };

  static getUmmahPosts = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    const status = req.query.status as string;
    const posts = await adminService.getUmmahPosts(status);
    ResponseBuilder.success(res, posts, 'Ummah posts retrieved successfully');
  };

  static createUmmahResource = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    const resource = await adminService.createUmmahResource(req.body);
    ResponseBuilder.success(res, resource, 'Resource guide created successfully', HttpStatus.CREATED);
  };

  static deleteUmmahResource = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    const { id } = req.params;
    const result = await adminService.deleteUmmahResource(id);
    ResponseBuilder.success(res, result, 'Resource guide deleted successfully');
  };
}
