import mongoose from 'mongoose';
import dotenv from 'dotenv';
import argon2 from 'argon2';
import { User, Profile } from '../models';

dotenv.config();

const MONGODB_URI = process.env.MONGODB_URI || 'mongodb://localhost:27017/halalswipe_db';

async function main() {
  console.log('🌱 Starting HalalSwipe MongoDB seed...');
  await mongoose.connect(MONGODB_URI);

  const hashedPassword = await argon2.hash('HalalPassword123!', {
    type: argon2.argon2id,
  });

  // 1. Seed Admin
  let admin = await User.findOne({ email: 'admin@halalswipe.com' });
  if (!admin) {
    admin = await User.create({
      email: 'admin@halalswipe.com',
      phoneNumber: '+8801700000001',
      passwordHash: hashedPassword,
      role: 'ADMIN',
      isVerified: true,
    });
    await Profile.create({
      userId: admin._id,
      fullName: 'HalalSwipe Super Admin',
      gender: 'MALE',
      dateOfBirth: new Date('1990-01-01'),
      city: 'Dhaka',
      country: 'Bangladesh',
      isCompleted: true,
      wizardStepCompleted: 6,
    });
  }

  // 2. Seed Groom
  let groom = await User.findOne({ email: 'ahmed@halalswipe.com' });
  if (!groom) {
    groom = await User.create({
      email: 'ahmed@halalswipe.com',
      phoneNumber: '+8801700000002',
      passwordHash: hashedPassword,
      role: 'USER',
      isVerified: true,
    });
    await Profile.create({
      userId: groom._id,
      fullName: 'Ahmed Farooq',
      gender: 'MALE',
      dateOfBirth: new Date('1996-05-15'),
      heightCm: 178,
      city: 'Dhaka',
      country: 'Bangladesh',
      practicingLevel: 'ALWAYS_PRAYING',
      eatsHalalStrictly: true,
      smokesOrDrinks: false,
      hasHijabOrBeard: true,
      profession: 'Software Engineer',
      maritalStatus: 'Never Married',
      bio: 'Striving to build a Sunnah-focused family centered around mutual love and Barakah.',
      wizardStepCompleted: 6,
      isCompleted: true,
    });
  }

  // 3. Seed Bride
  let bride = await User.findOne({ email: 'fatima@halalswipe.com' });
  if (!bride) {
    bride = await User.create({
      email: 'fatima@halalswipe.com',
      phoneNumber: '+8801700000003',
      passwordHash: hashedPassword,
      role: 'USER',
      isVerified: true,
    });
    await Profile.create({
      userId: bride._id,
      fullName: 'Fatima Al-Zahra',
      gender: 'FEMALE',
      dateOfBirth: new Date('1998-08-20'),
      heightCm: 165,
      city: 'Dhaka',
      country: 'Bangladesh',
      practicingLevel: 'ALWAYS_PRAYING',
      eatsHalalStrictly: true,
      smokesOrDrinks: false,
      hasHijabOrBeard: true,
      profession: 'Architect',
      maritalStatus: 'Never Married',
      waliName: 'Dr. Tariq Al-Zahra (Father)',
      waliPhone: '+8801700000099',
      bio: 'Passionate about Islamic geometry, books, and family values.',
      wizardStepCompleted: 6,
      isCompleted: true,
    });
  }

  console.log('✅ MongoDB Seed completed successfully:');
  console.log(` - Admin: ${admin.email}`);
  console.log(` - Groom: ${groom.email}`);
  console.log(` - Bride: ${bride.email}`);
}

main()
  .catch((e) => {
    console.error(e);
    process.exit(1);
  })
  .finally(async () => {
    await mongoose.disconnect();
  });
