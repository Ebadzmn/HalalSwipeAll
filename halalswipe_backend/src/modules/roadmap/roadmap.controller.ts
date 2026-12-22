import { CompatibilityJourneyService } from './compatibility-journey.service';
import { Request, Response } from 'express';
import { RoadmapService } from './roadmap.service';
import { BarakahRoomService, BarakahTokenActor } from './barakah-room.service';
import { AuthenticatedRequest } from '../../common/interfaces/authenticated-request.interface';
import { ResponseBuilder } from '../../common/utils/response-builder';
import { HttpStatus } from '../../common/constants/http-status';
import { WaliGuestPayload } from '../../common/utils/jwt.util';

export interface BarakahTokenRequest extends AuthenticatedRequest {
  waliGuest?: WaliGuestPayload;
}

const journeyService = new CompatibilityJourneyService();
const roadmapService = new RoadmapService();
const barakahRoomService = new BarakahRoomService();

export class RoadmapController {
  static getProgress = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    const { matchId } = req.params;
    const progress = await roadmapService.getRoadmapProgress(req.user!.id, matchId);
    ResponseBuilder.success(res, progress, 'Roadmap progress retrieved');
  };

  static requestStart = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    const { matchId } = req.params;
    const result = await roadmapService.requestRoadmapStart(req.user!.id, matchId);
    ResponseBuilder.success(res, result, 'Roadmap start request processed');
  };

  static respondStart = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    const { matchId } = req.params;
    const { action } = req.body;
    const result = await roadmapService.respondRoadmapStart(req.user!.id, matchId, action);
    ResponseBuilder.success(res, result, 'Roadmap start response recorded');
  };

  static approveStage = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    const { matchId } = req.params;
    const { stage, notes, timeline } = req.body;
    const result = await roadmapService.approveStage(req.user!.id, matchId, stage, notes, timeline);
    ResponseBuilder.success(res, result, 'Roadmap stage approved');
  };

  static toggleTopic = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    const { matchId } = req.params;
    const { topic } = req.body;
    const result = await roadmapService.toggleTopic(req.user!.id, matchId, topic);
    ResponseBuilder.success(res, result, 'Roadmap topic updated');
  };

  static submitReflection = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    const { matchId } = req.params;
    const result = await roadmapService.submitReflection(req.user!.id, matchId, req.body);
    ResponseBuilder.success(res, result, 'Private reflection saved');
  };

  static pauseRoadmap = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    const { matchId } = req.params;
    const { reason } = req.body;
    const result = await roadmapService.pauseRoadmap(req.user!.id, matchId, reason);
    ResponseBuilder.success(res, result, 'Roadmap pause status toggled');
  };

  static recalculateCompatibility = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    const { matchId } = req.params;
    const result = await roadmapService.recalculateCompatibility(req.user!.id, matchId);
    ResponseBuilder.success(res, result, 'Compatibility score recalculated');
  };

  static getCompatibilityJourney = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    const result = await journeyService.getJourney(req.user!.id, req.params.matchId);
    ResponseBuilder.success(res, result, 'Compatibility journey retrieved');
  };

  static getTopicQuestions = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    const result = await journeyService.getTopicQuestions(req.user!.id, req.params.matchId, req.params.topic);
    ResponseBuilder.success(res, result, 'Guided topic questions retrieved');
  };

  static submitTopicAnswers = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    const result = await journeyService.submitAnswers(
      req.user!.id,
      req.params.matchId,
      req.params.topic,
      req.body.answers,
      req.body.note,
    );
    ResponseBuilder.success(res, result, 'Guided topic answers saved');
  };

  static toggleNikahTask = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    const { matchId } = req.params;
    const { taskId } = req.body;
    const result = await roadmapService.toggleNikahTask(req.user!.id, matchId, taskId);
    ResponseBuilder.success(res, result, 'Nikah checklist task updated');
  };

  static scheduleBarakahMeeting = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    const { matchId, scheduledAt, durationMin, waliName, waliRelationship, agendaNote, waliEmail } = req.body;
    const meeting = await barakahRoomService.scheduleMeeting(
      req.user!.id,
      matchId,
      scheduledAt,
      durationMin,
      waliName,
      waliRelationship,
      agendaNote,
      waliEmail,
    );
    ResponseBuilder.success(res, meeting, 'Barakah Room meeting scheduled', HttpStatus.CREATED);
  };

  static inviteWali = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    const { meetingId } = req.params;
    const { waliEmail, waliName, waliRelationship } = req.body;
    const result = await barakahRoomService.inviteWali(
      req.user!.id,
      meetingId,
      waliEmail,
      waliName,
      waliRelationship,
    );
    ResponseBuilder.success(res, result, 'Wali invitation sent');
  };

  static cancelBarakahMeeting = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    const result = await barakahRoomService.cancelMeeting(req.user!.id, req.params.meetingId);
    ResponseBuilder.success(res, result, 'Barakah Room meeting cancelled');
  };

  static requestWaliOtp = async (req: Request, res: Response): Promise<void> => {
    const { inviteToken } = req.body;
    const result = await barakahRoomService.requestWaliOtp(inviteToken);
    ResponseBuilder.success(res, result, 'Verification code sent to invited Wali email');
  };

  static verifyWaliOtp = async (req: Request, res: Response): Promise<void> => {
    const { inviteToken, otp } = req.body;
    const result = await barakahRoomService.verifyWaliOtp(inviteToken, otp);
    ResponseBuilder.success(res, result, 'Wali verified successfully');
  };

  static getMeetingToken = async (req: BarakahTokenRequest, res: Response): Promise<void> => {
    const { meetingId } = req.params;
    const actor: BarakahTokenActor = req.waliGuest
      ? {
          kind: 'WALI_GUEST',
          meetingId: req.waliGuest.meetingId,
          waliEmail: req.waliGuest.waliEmail,
          waliName: req.waliGuest.waliName,
        }
      : {
          kind: 'USER',
          userId: req.user!.id,
          email: req.user!.email,
          role: req.user!.role,
        };

    const details = await barakahRoomService.getMeetingToken(actor, meetingId);
    ResponseBuilder.success(res, details, 'Meeting token generated');
  };
}

