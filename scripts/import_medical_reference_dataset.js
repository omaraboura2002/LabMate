/*
  Usage:
  1. npm install firebase-admin
  2. Download a Firebase service account JSON file.
  3. Set GOOGLE_APPLICATION_CREDENTIALS=/absolute/path/to/serviceAccount.json
  4. node scripts/import_medical_reference_dataset.js
*/

const admin = require('firebase-admin');
const fs = require('fs');
const path = require('path');

const datasetPath = path.join(
  __dirname,
  '..',
  'assets',
  'data',
  'medical_reference_dataset.json',
);

admin.initializeApp();
const db = admin.firestore();

async function importCollection(collectionName, items) {
  const batch = db.batch();

  items.forEach((item) => {
    const { id, ...data } = item;
    const docRef = db.collection(collectionName).doc(id);
    batch.set(docRef, data, { merge: true });
  });

  await batch.commit();
  console.log(`Imported ${items.length} documents into ${collectionName}`);
}

async function main() {
  const raw = fs.readFileSync(datasetPath, 'utf8');
  const dataset = JSON.parse(raw);

  const collectionNames = [
    'medical_tests',
    'reference_ranges',
    'critical_thresholds',
    'pre_test_instructions',
    'restrictions',
    'simple_explanations',
    'lifestyle_recommendations',
  ];

  for (const collectionName of collectionNames) {
    const items = dataset[collectionName] || [];
    await importCollection(collectionName, items);
  }

  console.log('Medical reference dataset import complete.');
}

main().catch((error) => {
  console.error('Import failed:', error);
  process.exit(1);
});
