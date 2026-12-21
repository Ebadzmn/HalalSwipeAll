import { Response } from 'express';
import { ReadinessService } from './readiness.service';
import { AuthenticatedRequest } from '../../common/interfaces/authenticated-request.interface';
import { ResponseBuilder } from '../../common/utils/response-builder';

const service = new ReadinessService();

export class ReadinessController {
  static questions = async (_req: AuthenticatedRequest, res: Response): Promise<void> => {
    ResponseBuilder.success(res, service.getQuestions(), 'Readiness questions retrieved');
  };

  static status = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    ResponseBuilder.success(res, await service.getStatus(req.user!.id), 'Readiness status retrieved');
  };

  static submit = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    ResponseBuilder.success(res, await service.submit(req.user!.id, req.body.answers), 'Readiness quiz submitted');
  };

  static saveIntentStatement = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    ResponseBuilder.success(res, await service.saveIntentStatement(req.user!.id, req.body.statement), 'Intent statement saved');
  };
}
