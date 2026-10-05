import mongoose from 'mongoose';
import dotenv from 'dotenv';
import { UmmahPost, UmmahComment, UmmahLike, UmmahResource } from '../models';

dotenv.config();

const MONGODB_URI = process.env.MONGODB_URI || 'mongodb://localhost:27017/halalswipe_db';

async function main() {
  console.log('🌱 Cleaning demo posts & seeding Ummah educational resources...');
  await mongoose.connect(MONGODB_URI);

  // 1. Delete all demo posts, comments and likes to start fresh
  const deletedPosts = await UmmahPost.deleteMany({});
  const deletedComments = await UmmahComment.deleteMany({});
  const deletedLikes = await UmmahLike.deleteMany({});

  console.log(`🗑️ Deleted ${deletedPosts.deletedCount} posts, ${deletedComments.deletedCount} comments, ${deletedLikes.deletedCount} likes.`);

  // 2. Clear and seed only Educational & Fiqh Resources
  await UmmahResource.deleteMany({});
  await UmmahResource.create([
    {
      title: 'The Essential 50 Pre-Marital Questions in Islam',
      slug: 'essential-50-pre-marital-questions',
      category: 'Guides & Checklist',
      readTime: '6 min read',
      iconName: 'menu_book_rounded',
      orderIndex: 1,
      content: `### 1. Deen and Practice
1. How do you describe your connection with the Quran and daily Salah?
2. What are your aspirations regarding Islamic knowledge and Sunnah habits?
3. How do you envision raising children within an Islamic framework?

### 2. Family Dynamics & In-Laws
4. What role do parents and extended family play in your everyday decisions?
5. How do you approach living arrangements (independent vs. with family)?

### 3. Finances & Career
6. What are your perspectives on household financial contributions and budgeting?
7. How do you view savings, emergency funds, and Halal investments?`,
    },
    {
      title: 'Rights and Responsibilities of Husband & Wife in Sunnah',
      slug: 'rights-and-responsibilities-sunnah',
      category: 'Islamic Teachings',
      readTime: '10 min read',
      iconName: 'auto_stories_rounded',
      orderIndex: 2,
      content: `### Mutual Kindness and Respect (Mawaddah & Rahmah)
Allah says: *"And among His signs is that He created for you mates from among yourselves, that you may find tranquility in them; and He placed between you affection and mercy."* (Surah Ar-Rum 30:21)

#### Core Rights of the Wife:
- Financial maintenance (Nafaqah) with honor and generosity.
- Compassionate companionship (Husn al-Mu'asharah).
- Protection of her personal wealth and mahr.

#### Core Rights of the Husband:
- Respect as the spiritual leader (Qawwam) of the household.
- Protection of family honor and secrets.
- Mutual consultation in major family decisions (Shura).`,
    },
    {
      title: 'Understanding Mahr: Sunnah Guidance & Modern Realities',
      slug: 'understanding-mahr-guide',
      category: 'Fiqh & Nikah',
      readTime: '5 min read',
      iconName: 'verified_rounded',
      orderIndex: 3,
      content: `### The Purpose of Mahr in Islam
Mahr is an obligatory gift from the groom to the bride upon marriage. It symbolizes respect, commitment, and financial readiness.

#### Key Principles:
1. **Ease and Barakah:** The Prophet (ﷺ) said: *"The best of marriages are those that are made most easy."*
2. **Bride's Exclusive Right:** The Mahr belongs entirely to the bride; no family member has a claim over it unless she freely gifts it.
3. **Prompt vs. Deferred:** Mahr can be paid upfront (Mu'ajjal) or scheduled reasonably upon mutual agreement (Mu'ajjal).`,
    },
    {
      title: 'Navigating Cultural Expectations with Islamic Principles',
      slug: 'cultural-expectations-with-islamic-principles',
      category: 'Family Advice',
      readTime: '8 min read',
      iconName: 'family_restroom_rounded',
      orderIndex: 4,
      content: `### Balancing Tradition and Shariah
Culture often brings rich community ties and celebration, but must never violate Islamic guidelines or burden either family with un-Islamic pressures.

#### Recommended Action Steps:
- Involve Walis and elders early to establish open communication.
- Focus on the Sunnah of Nikah over extravagant, debt-inducing events.
- Keep the intentions centered on pleasing Allah.`,
    },
  ]);

  console.log('✅ Ummah educational resources updated. All demo posts have been removed.');
}

main()
  .catch((e) => {
    console.error(e);
    process.exit(1);
  })
  .finally(async () => {
    await mongoose.disconnect();
  });
