import fs from 'node:fs/promises';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import pool from '../src/config/db.js';

const scriptDirectory = path.dirname(fileURLToPath(import.meta.url));
const seedPath = path.resolve(scriptDirectory, '../database/postgres_seed.sql');

const citySeeds = [
  ['Delhi', 28.6139, 77.2090], ['Mumbai', 19.0760, 72.8777], ['Bengaluru', 12.9716, 77.5946],
  ['Kolkata', 22.5726, 88.3639], ['Chennai', 13.0827, 80.2707], ['Hyderabad', 17.3850, 78.4867],
  ['Pune', 18.5204, 73.8567], ['Ahmedabad', 23.0225, 72.5714], ['Jaipur', 26.9124, 75.7873],
  ['Surat', 21.1702, 72.8311], ['Lucknow', 26.8467, 80.9462], ['Kanpur', 26.4499, 80.3319],
  ['Nagpur', 21.1458, 79.0882], ['Indore', 22.7196, 75.8577], ['Thane', 19.2183, 72.9781],
  ['Bhopal', 23.2599, 77.4126], ['Visakhapatnam', 17.6868, 83.2185], ['Patna', 25.5941, 85.1376],
  ['Vadodara', 22.3072, 73.1812], ['Ghaziabad', 28.6692, 77.4538], ['Ludhiana', 30.9010, 75.8573],
  ['Agra', 27.1767, 78.0081], ['Nashik', 20.0059, 73.7797], ['Faridabad', 28.4089, 77.3178],
  ['Meerut', 28.9845, 77.7064], ['Rajkot', 22.3039, 70.8022], ['Kalyan', 19.2403, 73.1305],
  ['Vasai', 19.3919, 72.8397], ['Varanasi', 25.3176, 82.9739], ['Srinagar', 34.0837, 74.7973],
  ['Aurangabad', 19.8762, 75.3433], ['Dhanbad', 23.7957, 86.4304], ['Amritsar', 31.6340, 74.8723],
  ['Navi Mumbai', 19.0330, 73.0297], ['Allahabad', 25.4358, 81.8463], ['Ranchi', 23.3441, 85.3096],
  ['Howrah', 22.5958, 88.2636], ['Coimbatore', 11.0168, 76.9558], ['Jabalpur', 23.1815, 79.9864],
  ['Gwalior', 26.2183, 78.1828], ['Vijayawada', 16.5062, 80.6480]
];

const reportCategories = [
  ['Poor Lighting', 'Streetlights are not working along the public approach road.'],
  ['Harassment', 'Commuters reported repeated unwanted comments near the evening transit route.'],
  ['Suspicious Activity', 'Unidentified people were seen loitering near a low-visibility public area.'],
  ['Broken CCTV', 'The public surveillance camera appears inactive or misaligned.'],
  ['Isolated Area', 'This stretch has low footfall and limited visibility after sunset.'],
  ['Other', 'A damaged or obstructed pedestrian route is creating a safety concern.'],
  ['Safe Haven', 'A verified public assistance point is available near this location.'],
  ['Poor Lighting', 'Intermittent lighting creates dark patches along the route.'],
  ['Suspicious Activity', 'Late-night loitering has been reported near the road junction.'],
  ['Other', 'Rainwater or road maintenance is affecting safe pedestrian access.']
];

const buildNationwideReports = () => citySeeds.flatMap(([city, latitude, longitude], cityIndex) => (
  reportCategories.map(([category, description], categoryIndex) => {
    const reportId = 1000 + (cityIndex * reportCategories.length) + categoryIndex + 1;
    const latitudeOffset = ((categoryIndex % 5) - 2) * 0.008;
    const longitudeOffset = ((Math.floor(categoryIndex / 5)) - 0.5) * 0.012;
    const severity = category === 'Safe Haven'
      ? 'Low'
      : ['High', 'Medium', 'Medium', 'Low', 'Medium'][categoryIndex % 5];
    const status = categoryIndex % 7 === 0 ? 'Resolved' : categoryIndex % 3 === 0 ? 'Under Review' : 'Unresolved';
    const verificationStatus = status === 'Resolved' ? 'Authority Verified' : status === 'Under Review' ? 'Unverified' : 'Publicly Live';

    return [
      reportId,
      2,
      `${category} test report in ${city}`,
      category,
      `${description} Test dataset entry for ${city}.`,
      Number((latitude + latitudeOffset).toFixed(6)),
      Number((longitude + longitudeOffset).toFixed(6)),
      `${city} community safety test zone`,
      severity,
      status,
      verificationStatus,
      `Synthetic nationwide test report for ${city}.`
    ];
  })
));

const insertNationwideReports = async () => {
  const reports = buildNationwideReports();
  const valuePlaceholders = [];
  const parameters = [];

  reports.forEach((report, reportIndex) => {
    const offset = reportIndex * 12;
    valuePlaceholders.push(`(${Array.from({ length: 12 }, (_, fieldIndex) => `$${offset + fieldIndex + 1}`).join(', ')})`);
    parameters.push(...report);
  });

  await pool.query(
    `INSERT INTO reports
      (id, user_id, title, category, description, latitude, longitude, address, severity, status, verification_status, ai_summary)
     VALUES ${valuePlaceholders.join(', ')}
     ON CONFLICT (id) DO NOTHING`,
    parameters
  );
  await pool.query("SELECT setval('reports_id_seq', (SELECT MAX(id) FROM reports))");
  console.log(`Loaded ${reports.length} nationwide dummy reports across ${citySeeds.length} cities.`);
};

try {
  const sql = await fs.readFile(seedPath, 'utf8');
  await pool.query(sql);
  await insertNationwideReports();
  console.log('Demo users, safe havens, and reports loaded successfully.');
} catch (error) {
  console.error(`Could not load demo data: ${error.message}`);
  process.exitCode = 1;
} finally {
  await pool.end();
}
