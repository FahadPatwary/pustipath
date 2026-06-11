// Firebase Configuration Check Script
// Run this to verify your Firebase setup before starting the dev server

const fs = require('fs');
const path = require('path');

console.log('🔍 Checking Firebase Configuration...\n');

// Check .env.local exists
const envPath = path.join(__dirname, '.env.local');
if (!fs.existsSync(envPath)) {
  console.error('❌ .env.local file not found!');
  process.exit(1);
}

console.log('✅ .env.local file exists');

// Load environment variables
require('dotenv').config({ path: envPath });

// Check required variables
const required = [
  'NEXT_PUBLIC_FIREBASE_API_KEY',
  'NEXT_PUBLIC_FIREBASE_AUTH_DOMAIN',
  'NEXT_PUBLIC_FIREBASE_PROJECT_ID',
  'FIREBASE_PROJECT_ID',
  'FIREBASE_CLIENT_EMAIL',
  'FIREBASE_PRIVATE_KEY',
  'SESSION_SECRET'
];

let allPresent = true;
for (const key of required) {
  const value = process.env[key];
  if (!value || value.includes('TODO') || value.includes('YOUR_') || value.includes('GENERATE_')) {
    console.error(`❌ ${key} is missing or not configured`);
    allPresent = false;
  } else {
    console.log(`✅ ${key} is configured`);
  }
}

if (!allPresent) {
  console.error('\n❌ Some environment variables are missing. Please complete .env.local');
  process.exit(1);
}

console.log('\n✅ All environment variables are configured!');
console.log('\n⚠️  IMPORTANT: Before running the dev server, you MUST:');
console.log('   1. Enable Firebase Authentication in Firebase Console');
console.log('   2. Create Firestore Database in Firebase Console');
console.log('   3. Enable Firebase Storage in Firebase Console');
console.log('\n   Go to: https://console.firebase.google.com/project/pushtipathbd');
console.log('\n   Without these services enabled, the app will hang or show errors.');
