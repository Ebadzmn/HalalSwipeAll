import { Response } from 'express';
import { AzuraService } from './azura.service';
import { AzuraSettingsService } from './azura.settings.service';
import { AuthenticatedRequest } from '../../common/interfaces/authenticated-request.interface';
import { ResponseBuilder } from '../../common/utils/response-builder';

const azuraService = new AzuraService();
const settingsService = new AzuraSettingsService();

export class AzuraController {
  static ask = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    const { prompt, sessionId, targetProfileId, category } = req.body;
    const answer = await azuraService.askAdvisor(
      req.user!.id,
      prompt,
      sessionId,
      targetProfileId,
      category,
    );
    ResponseBuilder.success(res, answer, 'Azura response generated');
  };

  static getSettings = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    ResponseBuilder.success(res, await settingsService.getSettings(req.user!.id), 'Azura settings retrieved');
  };

  static updateSettings = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    const { consent, shareMyProfile, shareMatchProfile } = req.body;
    const settings = await settingsService.updateSettings(req.user!.id, { consent, shareMyProfile, shareMatchProfile });
    ResponseBuilder.success(res, settings, 'Azura settings updated');
  };

  static clearAllSessions = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    const result = await settingsService.deleteAllSessions(req.user!.id);
    ResponseBuilder.success(res, result, 'All Azura conversations deleted');
  };

  static getSessions = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    const sessions = await azuraService.getUserSessions(req.user!.id);
    ResponseBuilder.success(res, sessions, 'Azura conversation sessions retrieved');
  };

  static getSession = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    const { sessionId } = req.params;
    const history = await azuraService.getSessionHistory(req.user!.id, sessionId);
    ResponseBuilder.success(res, history, 'Azura conversation session retrieved');
  };

  static clearSession = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    const { sessionId } = req.params;
    await azuraService.clearSession(req.user!.id, sessionId);
    ResponseBuilder.success(res, null, 'Azura conversation session cleared');
  };
}

