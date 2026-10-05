import { Response } from 'express';
import { UmmahService } from './ummah.service';
import { AuthenticatedRequest } from '../../common/interfaces/authenticated-request.interface';
import { ResponseBuilder } from '../../common/utils/response-builder';
import { HttpStatus } from '../../common/constants/http-status';

const ummahService = new UmmahService();

export class UmmahController {
  static getPosts = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    const { page, limit, category, sort } = req.query;
    const result = await ummahService.getPosts(
      req.user!.id,
      page ? Number(page) : 1,
      limit ? Number(limit) : 20,
      category as string,
      sort as string,
    );
    ResponseBuilder.success(res, result.posts, 'Ummah posts fetched successfully', HttpStatus.OK, result.meta);
  };

  static getPostById = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    const { postId } = req.params;
    const post = await ummahService.getPostById(req.user!.id, postId);
    ResponseBuilder.success(res, post, 'Post fetched successfully');
  };

  static createPost = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    const post = await ummahService.createPost(req.user!.id, req.body);
    ResponseBuilder.success(res, post, 'Discussion published successfully', HttpStatus.CREATED);
  };

  static deletePost = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    const { postId } = req.params;
    const result = await ummahService.deletePost(req.user!.id, postId);
    ResponseBuilder.success(res, result, 'Post deleted successfully');
  };

  static toggleLike = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    const { postId } = req.params;
    const result = await ummahService.toggleLike(req.user!.id, postId);
    ResponseBuilder.success(res, result, result.liked ? 'Post liked' : 'Post unliked');
  };

  static getComments = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    const { postId } = req.params;
    const { page, limit } = req.query;
    const result = await ummahService.getComments(
      postId,
      page ? Number(page) : 1,
      limit ? Number(limit) : 50,
    );
    ResponseBuilder.success(res, result.comments, 'Comments fetched successfully', HttpStatus.OK, result.meta);
  };

  static addComment = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    const { postId } = req.params;
    const comment = await ummahService.addComment(req.user!.id, postId, req.body);
    ResponseBuilder.success(res, comment, 'Comment added successfully', HttpStatus.CREATED);
  };

  static deleteComment = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    const { commentId } = req.params;
    const result = await ummahService.deleteComment(req.user!.id, commentId);
    ResponseBuilder.success(res, result, 'Comment deleted successfully');
  };

  static getResources = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    const { category } = req.query;
    const resources = await ummahService.getResources(category as string);
    ResponseBuilder.success(res, resources, 'Ummah resources fetched successfully');
  };

  static getResourceDetail = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    const { idOrSlug } = req.params;
    const resource = await ummahService.getResourceDetail(idOrSlug);
    ResponseBuilder.success(res, resource, 'Resource detail fetched successfully');
  };
}
