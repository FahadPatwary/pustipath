/**
 * Seed script: pushes hardcoded recipes and educational modules to Firestore.
 * Run once: npx ts-node -r tsconfig-paths/register scripts/seed-content.ts
 *
 * Requires FIREBASE_SERVICE_ACCOUNT env var pointing to service-account.json
 * OR the GOOGLE_APPLICATION_CREDENTIALS env var set.
 */

import * as admin from 'firebase-admin'
import * as path from 'path'
import * as fs from 'fs'

// ─── Init ─────────────────────────────────────────────────────────────────────
const saPath = process.env.FIREBASE_SERVICE_ACCOUNT
  || path.join(__dirname, '../service-account.json')

if (!admin.apps.length) {
  const serviceAccount = JSON.parse(fs.readFileSync(saPath, 'utf8'))
  admin.initializeApp({
    credential: admin.credential.cert(serviceAccount),
  })
}

const db = admin.firestore()

// ─── Recipes ──────────────────────────────────────────────────────────────────
const RECIPES = [
  {
    title: 'মোরিঙ্গা ডাল খিচুড়ি',
    emoji: '🥘',
    hero_color: '#2E7D32',
    cost: '৩৫ টাকা',
    cook_time: '২০ মিনিট',
    tags: ['প্রোটিন', 'নিরামিষ'],
    ingredients: ['১ কাপ চাল', '½ কাপ মসুর ডাল', 'সজিনা পাতা ১ মুঠো', 'হলুদ, লবণ, তেল'],
    suitable_for: ['yellow', 'green'],
    youtube_video_id: 'TLmgKnDwOSA',
    instructions: 'চাল ও ডাল ভালো করে ধুয়ে নিন। একটি পাত্রে তেল গরম করে হলুদ দিন। চাল, ডাল দিয়ে নাড়াচাড়া দিন। ২ কাপ পানি দিয়ে ঢাকন দিয়ে রান্না করুন। সজিনা পাতা যোগ করে লবণ দিয়ে রান্না সম্পন্ন করুন।',
    is_active: true,
    sort_order: 1,
  },
  {
    title: 'ডিম সবজি কারি',
    emoji: '🍳',
    hero_color: '#F59E0B',
    cost: '৪০ টাকা',
    cook_time: '১৫ মিনিট',
    tags: ['প্রোটিন', 'ভিটামিন এ'],
    ingredients: ['৩টি ডিম', 'পেঁয়াজ, টমেটো', 'গাজর, পালং শাক', 'মশলা ও তেল'],
    suitable_for: ['red', 'yellow'],
    youtube_video_id: 'j0j6_OFVjdE',
    instructions: 'ডিম সেদ্ধ করে ছাল ছাড়িয়ে নিন। তেলে পেঁয়াজ ভেজে নিন। টমেটো ও মশলা দিয়ে নাড়ান। গাজর দিয়ে রান্না করুন। শেষে পালং শাক দিয়ে ডিম যোগ করে রান্না সম্পন্ন করুন।',
    is_active: true,
    sort_order: 2,
  },
  {
    title: 'কুমড়া ডাল ঝোল',
    emoji: '🎃',
    hero_color: '#E65100',
    cost: '৩০ টাকা',
    cook_time: '২৫ মিনিট',
    tags: ['নিরামিষ', 'ভিটামিন এ'],
    ingredients: ['মিষ্টি কুমড়া ২ কাপ', 'মুগ ডাল ½ কাপ', 'কাঁচা মরিচ', 'সরষে তেল'],
    suitable_for: ['green'],
    youtube_video_id: 'P6yUFBMKZnw',
    instructions: 'কুমড়া ছোট টুকরো করে নিন। মুগ ডাল আলাদা সেদ্ধ করুন। তেলে সরষে ফোড়ন দিয়ে কুমড়া ভুনুন। ডাল যোগ করে পানি দিয়ে মসলা যোগ করুন। নরম হলে কাঁচা মরিচ দিয়ে নামান।',
    is_active: true,
    sort_order: 3,
  },
  {
    title: 'মুরগির স্যুপ',
    emoji: '🍲',
    hero_color: '#0277BD',
    cost: '৬০ টাকা',
    cook_time: '৩০ মিনিট',
    tags: ['উচ্চ প্রোটিন'],
    ingredients: ['মুরগির মাংস ২০০ গ্রাম', 'গাজর, আলু', 'আদা-রসুন বাটা', 'লবণ ও ধনেপাতা'],
    suitable_for: ['red'],
    youtube_video_id: 'oqIpOYlhVoE',
    instructions: 'মুরগির মাংস ধুয়ে ছোট টুকরো করুন। পাত্রে মাংস, আদা-রসুন বাটা ও ৩ কাপ পানি দিয়ে রান্না করুন। আলু ও গাজর যোগ করে লবণ দিয়ে নরম হওয়া পর্যন্ত রান্না করুন। ধনেপাতা দিয়ে পরিবেশন করুন।',
    is_active: true,
    sort_order: 4,
  },
  {
    title: 'পালং শাকের ভর্তা',
    emoji: '🥬',
    hero_color: '#558B2F',
    cost: '২০ টাকা',
    cook_time: '১০ মিনিট',
    tags: ['নিরামিষ', 'ভিটামিন এ'],
    ingredients: ['পালং শাক ১ আঁটি', 'রসুন ৪ কোয়া', 'শুকনো মরিচ', 'সরষে তেল ও লবণ'],
    suitable_for: ['yellow', 'green'],
    youtube_video_id: 'YoOhz0WFPHU',
    instructions: 'পালং শাক ধুয়ে সেদ্ধ করুন। রসুন ও শুকনো মরিচ ভুনে বাটার মতো রাখুন। শাকের সাথে মিশিয়ে সরষে তেল ও লবণ দিয়ে মেখে নিন।',
    is_active: true,
    sort_order: 5,
  },
  {
    title: 'মিষ্টি আলু পুডিং',
    emoji: '🍠',
    hero_color: '#6A1B9A',
    cost: '২৫ টাকা',
    cook_time: '২০ মিনিট',
    tags: ['নিরামিষ', 'ভিটামিন এ'],
    ingredients: ['মিষ্টি আলু ২টি', 'দুধ ½ কাপ', 'গুড় ২ চামচ', 'এলাচ ও দারুচিনি'],
    suitable_for: ['green'],
    youtube_video_id: 'xc0H3LMZGXY',
    instructions: 'মিষ্টি আলু সেদ্ধ করে পেস্ট করুন। দুধ ও গুড় মিশিয়ে আলুর পেস্টের সাথে মাখান। এলাচ ও দারুচিনি গুঁড়ো মিশিয়ে পরিবেশন করুন।',
    is_active: true,
    sort_order: 6,
  },
]

// ─── Modules ──────────────────────────────────────────────────────────────────
const MODULES = [
  {
    module_number: 1,
    title: 'গর্ভবতী নারীর পরিচর্যা',
    subtitle: 'গর্ভাবস্থায় পুষ্টি, স্বাস্থ্য পরীক্ষা ও বিপদচিহ্ন',
    icon_name: 'pregnant_woman',
    icon_color: '#8B5CF6',
    is_active: true,
    sort_order: 1,
    lessons: [
      {
        lesson_id: '১.১',
        title: 'গর্ভাবস্থায় পুষ্টি এবং জীবনযাপন',
        type: 'text',
        duration_min: 10,
        sort_order: 1,
        content_sections: [
          { heading: 'পুষ্টি', body: 'গর্ভবতী মাকে অবশ্যই শক্তিদায়ক, শরীর বৃদ্ধিকারক এবং রোগ প্রতিরোধক সুষম খাবার খেতে হবে এবং স্বাভাবিকের চেয়ে প্রতি বেলায় অন্তত এক মুঠো খাবার বেশি খেতে হবে।' },
          { heading: 'সাপ্লিমেন্ট বা ঔষধ', body: 'প্রশিক্ষণপ্রাপ্ত স্বাস্থ্যকর্মীর পরামর্শ অনুযায়ী মাকে নিয়মিত আয়রন, ফলিক এসিড এবং ক্যালসিয়াম ট্যাবলেট খেতে হবে।' },
          { heading: 'বিশ্রাম ও জীবনযাপন', body: 'মাকে প্রতিদিন রাতে অন্তত ৮ ঘণ্টা ঘুমাতে হবে এবং দিনে কমপক্ষে ২ ঘণ্টা বিশ্রাম নিতে হবে।' },
        ],
        questions: [
          { question: 'গর্ভবতী মাকে প্রতি বেলায় স্বাভাবিকের চেয়ে কতটুকু বেশি খাবার খেতে হবে?', options: ['অন্তত এক মুঠো বেশি', 'দুই মুঠো বেশি', 'খাবারের পরিমাণ একই থাকবে', 'অর্ধেক বাটি বেশি'], correct_index: 0, explanation: 'গর্ভবতী মায়ের শক্তির চাহিদা বেশি।', xp_reward: 10 },
          { question: 'একজন গর্ভবতী মায়ের প্রতি রাতে কমপক্ষে কত ঘণ্টা ঘুমানো উচিত?', options: ['৬ ঘণ্টা', '৭ ঘণ্টা', '৮ ঘণ্টা', '১০ ঘণ্টা'], correct_index: 2, explanation: 'গর্ভবতী মায়ের রাতে অন্তত ৮ ঘণ্টা ঘুম দরকার।', xp_reward: 10 },
        ],
      },
      {
        lesson_id: '১.২',
        title: 'গর্ভকালীন স্বাস্থ্য পরীক্ষা (এএনসি) এবং বিপদচিহ্ন',
        type: 'text',
        duration_min: 12,
        sort_order: 2,
        content_sections: [
          { heading: 'গর্ভকালীন স্বাস্থ্য পরীক্ষা (ANC)', body: 'গর্ভাবস্থায় একজন মাকে কমপক্ষে চারবার স্বাস্থ্যকেন্দ্রে গিয়ে চেকআপ করাতে হবে।' },
          { heading: 'বিপদচিহ্ন', body: 'রক্তস্রাব, তীব্র মাথাব্যথা, খিঁচুনি — এগুলো গুরুতর বিপদচিহ্ন।' },
        ],
        questions: [
          { question: 'গর্ভাবস্থায় কমপক্ষে কতবার স্বাস্থ্যকেন্দ্রে চেকআপ করাতে হবে?', options: ['দুইবার', 'তিনবার', 'চারবার', 'পাঁচবার'], correct_index: 2, explanation: 'কমপক্ষে চারটি ANC চেকআপ করা অত্যন্ত জরুরি।', xp_reward: 10 },
        ],
      },
    ],
  },
  {
    module_number: 2,
    title: 'নবজাতকের পরিচর্যা (০-২৮ দিন)',
    subtitle: 'তাৎক্ষণিক যত্ন, বুকের দুধ ও বিপদচিহ্ন',
    icon_name: 'child_care',
    icon_color: '#3B82F6',
    is_active: true,
    sort_order: 2,
    lessons: [
      {
        lesson_id: '২.১',
        title: 'তাৎক্ষণিক যত্ন এবং বুকের দুধ খাওয়ানো',
        type: 'text',
        duration_min: 10,
        sort_order: 1,
        content_sections: [
          { heading: 'উষ্ণতা এবং পরিচ্ছন্নতা', body: 'জন্মের পরপরই নবজাতককে পরিষ্কার কাপড় দিয়ে মুছে রাখতে হবে। ৭২ ঘণ্টা পার হওয়ার আগে গোসল করানো যাবে না।' },
          { heading: 'বুকের দুধ খাওয়ানো', body: 'জন্মের ১ ঘণ্টার মধ্যে শিশুকে বুকের দুধ খাওয়াতে হবে।' },
        ],
        questions: [
          { question: 'নবজাতককে প্রথমবার গোসল করানোর আগে কত ঘণ্টা অপেক্ষা করতে হবে?', options: ['২৪ ঘণ্টা', '৪৮ ঘণ্টা', '৭২ ঘণ্টা', '৯৬ ঘণ্টা'], correct_index: 2, explanation: '৭২ ঘণ্টা আগে গোসল করালে শিশু ঠান্ডায় অসুস্থ হতে পারে।', xp_reward: 10 },
        ],
      },
    ],
  },
  {
    module_number: 3,
    title: 'শিশুর পুষ্টি এবং পরিপূরক খাবার',
    subtitle: 'কঠিন খাবার শুরু, খাদ্য বৈচিত্র্য ও নিরাপত্তা',
    icon_name: 'restaurant',
    icon_color: '#16A34A',
    is_active: true,
    sort_order: 3,
    lessons: [
      {
        lesson_id: '৩.১',
        title: 'কঠিন খাবার শুরু করা (৬-২৩ মাস)',
        type: 'text',
        duration_min: 12,
        sort_order: 1,
        content_sections: [
          { heading: '৬-৮ মাস', body: 'দিনে ২ বার, ২৫০ মিলি বাটির অর্ধেক নরম ও চটকানো খাবার দিতে হবে।' },
          { heading: '৯-১১ মাস', body: 'দিনে ৩ বার, আধা-শক্ত বা শক্ত খাবার এবং ১-২ বার পুষ্টিকর নাস্তা দিতে হবে।' },
        ],
        questions: [
          { question: 'শিশুকে কত মাস বয়সে পরিপূরক খাবার শুরু করতে হবে?', options: ['৪ মাসে', '৫ মাসে', '৬ মাসে', '৮ মাসে'], correct_index: 2, explanation: 'ঠিক ৬ মাস বয়সে পরিপূরক খাবার শুরু করতে হবে।', xp_reward: 10 },
        ],
      },
    ],
  },
  {
    module_number: 4,
    title: 'শিশুর অপুষ্টি এবং অসুস্থতা প্রতিরোধ',
    subtitle: 'অপুষ্টির ধরন, ডায়রিয়া ও নিউমোনিয়া ব্যবস্থাপনা',
    icon_name: 'health_and_safety',
    icon_color: '#F97316',
    is_active: true,
    sort_order: 4,
    lessons: [
      {
        lesson_id: '৪.১',
        title: 'অপুষ্টি এবং অনুপুষ্টির ঘাটতি সম্পর্কে ধারণা',
        type: 'text',
        duration_min: 10,
        sort_order: 1,
        content_sections: [
          { heading: 'অপুষ্টির প্রকারভেদ', body: 'স্টান্টিং (বয়স অনুপাতে উচ্চতা কম), ওয়াস্টিং (উচ্চতা অনুপাতে ওজন কম), আন্ডারওয়েট (বয়স অনুপাতে ওজন কম)।' },
        ],
        questions: [
          { question: 'বয়স অনুপাতে উচ্চতা কম হলে কী বলে?', options: ['ওয়াস্টিং', 'স্টান্টিং', 'আন্ডারওয়েট', 'ম্যারাসমাস'], correct_index: 1, explanation: 'স্টান্টিং হলো দীর্ঘমেয়াদী অপুষ্টির ফলে উচ্চতা কম হওয়া।', xp_reward: 10 },
        ],
      },
    ],
  },
]

// ─── Seed function ─────────────────────────────────────────────────────────────
async function seed() {
  const now = new Date().toISOString()
  const batch = db.batch()

  // Seed recipes
  console.log('Seeding recipes...')
  for (const recipe of RECIPES) {
    const ref = db.collection('recipes').doc()
    batch.set(ref, { ...recipe, created_at: now, updated_at: now })
  }

  // Seed modules
  console.log('Seeding educational modules...')
  for (const mod of MODULES) {
    const ref = db.collection('educational_modules').doc()
    batch.set(ref, { ...mod, created_at: now, updated_at: now })
  }

  await batch.commit()
  console.log('✅ Seeded', RECIPES.length, 'recipes and', MODULES.length, 'modules.')
  process.exit(0)
}

seed().catch(err => { console.error(err); process.exit(1) })
