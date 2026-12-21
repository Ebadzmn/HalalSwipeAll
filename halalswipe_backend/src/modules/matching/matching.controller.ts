import { Response } from 'express';
import { MatchingService } from './matching.service';
import { AuthenticatedRequest } from '../../common/interfaces/authenticated-request.interface';
import { ResponseBuilder } from '../../common/utils/response-builder';

const matchingService = new MatchingService();

export class MatchingController {
  static getFeed = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    const result = await matchingService.getFeed(req.user!.id, req.query);
    ResponseBuilder.success(res, result, 'Potential matches feed retrieved');
  };

  static getDaily = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    const tz = Number(req.query.tzOffsetMinutes);
    const result = await matchingService.getDailyMatches(req.user!.id, Number.isFinite(tz) ? tz : 0);
    ResponseBuilder.success(res, result, 'Daily curated matches retrieved');
  };

  static getInsights = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    const result = await matchingService.getMatchInsights(req.user!.id, req.params.targetUserId);
    ResponseBuilder.success(res, result, 'Match insights retrieved');
  };

  static swipe = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    const { targetUserId, action } = req.body;
    const result = await matchingService.handleSwipe(req.user!.id, targetUserId, action);
    ResponseBuilder.success(res, result, 'Swipe action processed');
  };

  static getMatches = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    const result = await matchingService.getMatchesAndConversations(req.user!.id);
    ResponseBuilder.success(res, result, 'Matches and active conversations retrieved');
  };

  static getLikesReceived = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    const result = await matchingService.getLikesReceived(req.user!.id);
    ResponseBuilder.success(res, result, 'Incoming likes retrieved');
  };

  static unmatch = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    const { matchId, reason } = req.body;
    const result = await matchingService.unmatch(req.user!.id, matchId, reason);
    ResponseBuilder.success(res, result, 'Match closed successfully');
  };
}
