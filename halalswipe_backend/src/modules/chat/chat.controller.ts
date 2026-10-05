import { Response } from 'express';
import { ChatService } from './chat.service';
import { AuthenticatedRequest } from '../../common/interfaces/authenticated-request.interface';
import { ResponseBuilder } from '../../common/utils/response-builder';
import { HttpStatus } from '../../common/constants/http-status';

const chatService = new ChatService();

export class ChatController {
  static getMessages = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    const { matchId } = req.params;
    const { page, limit } = req.query;
    const messages = await chatService.getMessages(
      req.user!.id,
      matchId,
      page ? Number(page) : 1,
      limit ? Number(limit) : 50,
    );
    ResponseBuilder.success(res, messages, 'Messages retrieved');
  };

  static sendMessage = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    const { matchId, content, mediaUrl } = req.body;
    const message = await chatService.sendMessage(req.user!.id, matchId, content, mediaUrl);
    ResponseBuilder.success(res, message, 'Message sent', HttpStatus.CREATED);
  };
}
