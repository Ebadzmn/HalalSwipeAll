import { Response } from 'express';
import { RoadmapService } from './roadmap.service';
import { BarakahRoomService } from './barakah-room.service';
import { AuthenticatedRequest } from '../../common/interfaces/authenticated-request.interface';
import { ResponseBuilder } from '../../common/utils/response-builder';
import { HttpStatus } from '../../common/constants/http-status';

const roadmapService = new RoadmapService();
const barakahRoomService = new BarakahRoomService();

export class RoadmapController {
  static getProgress = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    const { matchId } = req.params;
    const progress = await roadmapService.getRoadmapProgress(req.user!.id, matchId);
    ResponseBuilder.success(res, progress, 'Roadmap progress retrieved');
  };

  static approveStage = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    const { matchId } = req.params;
    const { stage, notes } = req.body;
    const result = await roadmapService.approveStage(req.user!.id, matchId, stage, notes);
    ResponseBuilder.success(res, result, 'Roadmap stage approved');
  };

  static scheduleBarakahMeeting = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    const { matchId, scheduledAt, durationMin } = req.body;
    const meeting = await barakahRoomService.scheduleMeeting(req.user!.id, matchId, scheduledAt, durationMin);
    ResponseBuilder.success(res, meeting, 'Barakah Room meeting scheduled', HttpStatus.CREATED);
  };

  static getMeetingToken = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    const { meetingId } = req.params;
    const details = await barakahRoomService.getMeetingToken(req.user!.id, meetingId);
    ResponseBuilder.success(res, details, 'Meeting token generated');
  };
}
