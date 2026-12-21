import { Swipe } from '../../database/models';

/** True only if both users have LIKEd/SUPERLIKEd each other (a real match). */
export async function hasMutualLike(a: string, b: string): Promise<boolean> {
  const likes = await Swipe.find({
    $or: [
      { swiperId: a, swipedId: b },
      { swiperId: b, swipedId: a },
    ],
    action: { $in: ['LIKE', 'SUPERLIKE'] },
  })
    .select('swiperId')
    .lean();
  const swipers = new Set(likes.map((l) => l.swiperId.toString()));
  return swipers.has(a.toString()) && swipers.has(b.toString());
}
