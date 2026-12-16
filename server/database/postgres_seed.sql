-- WeSafe PostgreSQL Demo Seed Data

-- Insert Demo Users (bcrypt hash for "Password123!")
INSERT INTO users (id, name, email, phone, password_hash, role) VALUES
(1, 'WeSafe Security Admin', 'admin@wesafe.org', '+91 99999 00000', '$2a$10$779X3qg/f/7Dq55WqN9cO.W2y3v5p.M3cM5t5Q6E8T.Z/J0W0a8uS', 'admin'),
(2, 'Priya Sharma', 'priya@example.com', '+91 98123 45678', '$2a$10$779X3qg/f/7Dq55WqN9cO.W2y3v5p.M3cM5t5Q6E8T.Z/J0W0a8uS', 'user')
ON CONFLICT (id) DO NOTHING;

-- Reset serial sequence for users
SELECT setval('users_id_seq', (SELECT MAX(id) FROM users));

-- Insert Emergency Contacts
INSERT INTO emergency_contacts (id, user_id, name, phone, relationship, is_primary) VALUES
(1, 2, 'Ananya Sharma', '+91 98234 56789', 'Sister', TRUE),
(2, 2, 'Vikram Sharma', '+91 98345 67890', 'Father', FALSE),
(3, 2, 'Dr. Meera Sen', '+91 98456 78901', 'Mentor / Friend', FALSE)
ON CONFLICT (id) DO NOTHING;

SELECT setval('emergency_contacts_id_seq', (SELECT MAX(id) FROM emergency_contacts));

-- Insert Verified Safe Havens
INSERT INTO safe_havens (id, name, type, latitude, longitude, phone, is_24_7, verified) VALUES
(1, '24/7 MedPlus Pharmacy Safe Point', 'Pharmacy / First Aid', 28.5365, 77.3920, '+91 11 2345 6789', TRUE, TRUE),
(2, 'City Police Community Assistance Post #5', 'Police Booth', 28.5410, 77.3980, '112', TRUE, TRUE),
(3, 'Metro Station Passenger Care Hub', 'Transit Safe Zone', 28.5310, 77.3840, '+91 11 2233 4455', TRUE, TRUE)
ON CONFLICT (id) DO NOTHING;

SELECT setval('safe_havens_id_seq', (SELECT MAX(id) FROM safe_havens));

-- Insert Community Incident Reports
INSERT INTO reports (id, user_id, title, category, description, image_url, latitude, longitude, address, severity, status, verification_status, ai_summary) VALUES
(1, 2, 'Poor lighting near Sector 12 Bus Stop', 'Poor Lighting', 'Three continuous street lamps have been non-functional for past 2 weeks. The stretch from bus stand to metro pillar 42 is completely pitch dark after 7:30 PM.', 'https://images.unsplash.com/photo-1509198397868-475647b2a1e5?w=600&auto=format&fit=crop&q=80', 28.535517, 77.391029, 'Sector 12 Bus Stop, Main Market Road', 'Medium', 'Verified', 'Community Verified', 'Reported infrastructure lighting defect posing evening commute safety risks.'),
(2, 2, 'Suspicious group gathering near Campus Back Gate', 'Suspicious Activity', 'Group of unidentified men loitering on parked motorbikes without number plates, passing unwelcome remarks at passing students between 6 PM - 9 PM.', 'https://images.unsplash.com/photo-1517457373958-b7bdd4587205?w=600&auto=format&fit=crop&q=80', 28.542100, 77.401200, 'University North Gate Perimeter, Block C', 'High', 'Under Review', 'Unverified', 'Identified group loitering and harassment pattern in university vicinity.'),
(3, 2, 'Broken CCTV Camera at Pedestrian Subway', 'Broken CCTV', 'The surveillance camera dome at entrance B of the pedestrian underpass has been physically damaged and dislodged.', 'https://images.unsplash.com/photo-1557597774-9d273605dfa9?w=600&auto=format&fit=crop&q=80', 28.529800, 77.382400, 'Metro Underpass Exit 3, Central Ring', 'Medium', 'Resolved', 'Authority Verified', 'Damaged surveillance module creating security blindspot.'),
(4, 2, 'Isolated Pathway with dense overgrown bushes', 'Isolated Area', 'The pedestrian shortcut connecting the residential complex to the main boulevard is overgrown with bushes and lacks sightlines.', 'https://images.unsplash.com/photo-1448375240586-882707db888b?w=600&auto=format&fit=crop&q=80', 28.549200, 77.378900, 'Greenway Corridor Link, Sector 15A', 'Low', 'Verified', 'Community Verified', 'Secluded walkway with obstructed visibility.')
ON CONFLICT (id) DO NOTHING;

SELECT setval('reports_id_seq', (SELECT MAX(id) FROM reports));

-- Nationwide dummy reports for map, filtering, and route testing
INSERT INTO reports (id, user_id, title, category, description, latitude, longitude, address, severity, status, verification_status, ai_summary) VALUES
(13, 2, 'Poor lighting near Connaught Place', 'Poor Lighting', 'Streetlights along the outer circle are dim after midnight.', 28.631500, 77.216700, 'Connaught Place, New Delhi', 'Medium', 'Unresolved', 'Publicly Live', 'Night visibility concern in a high-footfall commercial area.'),
(14, 2, 'Harassment reports near Bandra station', 'Harassment', 'Commuters reported repeated catcalling near the west entrance during evening rush.', 19.054400, 72.840600, 'Bandra West, Mumbai', 'High', 'Under Review', 'Unverified', 'Repeated harassment concern near a busy transit entrance.'),
(15, 2, 'Broken CCTV at MG Road crossing', 'Broken CCTV', 'One camera is pointed away from the pedestrian crossing.', 12.975600, 77.605000, 'MG Road, Bengaluru', 'Medium', 'Verified', 'Community Verified', 'Surveillance blind spot reported at a busy crossing.'),
(16, 2, 'Suspicious activity near Salt Lake parking', 'Suspicious Activity', 'Unidentified people are loitering near the rear parking exit after 9 PM.', 22.586700, 88.417000, 'Sector V, Salt Lake, Kolkata', 'High', 'Unresolved', 'Publicly Live', 'Late-night loitering reported near a parking exit.'),
(17, 2, 'Isolated walkway by Marina Beach', 'Isolated Area', 'The southern walkway has low footfall and limited lighting after sunset.', 13.050000, 80.282400, 'Marina Beach, Chennai', 'Medium', 'Unresolved', 'Publicly Live', 'Low-visibility coastal walkway requires caution after sunset.'),
(18, 2, 'Flooded underpass near Himayatnagar', 'Other', 'Rainwater has reduced safe pedestrian access through the underpass.', 17.400000, 78.477200, 'Himayatnagar, Hyderabad', 'Medium', 'Under Review', 'Unverified', 'Waterlogging is affecting pedestrian movement.'),
(19, 2, 'Streetlight outage in Koregaon Park', 'Poor Lighting', 'Three lamps on the service road are not functioning.', 18.536200, 73.893900, 'Koregaon Park, Pune', 'Medium', 'Unresolved', 'Publicly Live', 'Multiple failed lights reduce visibility on the service road.'),
(20, 2, 'Harassment concern near C Scheme', 'Harassment', 'Students reported unwanted comments near the bus stop after evening classes.', 26.912400, 75.787300, 'C Scheme, Jaipur', 'High', 'Under Review', 'Unverified', 'Student safety concern reported around an evening bus stop.'),
(21, 2, 'Broken camera near Gomti Nagar metro', 'Broken CCTV', 'The camera at the east platform entrance appears inactive.', 26.846700, 80.946200, 'Gomti Nagar, Lucknow', 'Medium', 'Verified', 'Community Verified', 'Inactive camera creates a monitoring gap at the station entrance.'),
(22, 2, 'Suspicious loitering near Sector 17', 'Suspicious Activity', 'Repeated loitering reported near the underground parking access.', 30.733300, 76.779400, 'Sector 17, Chandigarh', 'Medium', 'Unresolved', 'Publicly Live', 'Suspicious activity reported near underground parking.'),
(23, 2, 'Poor lighting on Law Garden lane', 'Poor Lighting', 'The lane beside the public garden becomes dark after businesses close.', 23.022500, 72.571400, 'Law Garden, Ahmedabad', 'Medium', 'Unresolved', 'Publicly Live', 'Low lighting concern near a popular public space.'),
(24, 2, 'Isolated stretch near Marine Drive', 'Isolated Area', 'A quiet stretch has limited nearby open businesses late at night.', 21.170200, 72.831100, 'Marine Drive, Surat', 'Low', 'Verified', 'Community Verified', 'Low-footfall stretch requires additional awareness after dark.'),
(25, 2, 'Harassment concern near Clock Tower', 'Harassment', 'Multiple complaints mention verbal harassment near the evening market exit.', 30.316500, 78.032200, 'Clock Tower, Dehradun', 'High', 'Under Review', 'Unverified', 'Market exit has repeated evening harassment complaints.'),
(26, 2, 'Broken CCTV at railway approach road', 'Broken CCTV', 'The camera facing the pedestrian approach road is not recording.', 31.326000, 75.576200, 'Railway Station Road, Jalandhar', 'Medium', 'Unresolved', 'Publicly Live', 'Railway approach surveillance camera reported inactive.'),
(27, 2, 'Flooded footpath near Panaji bus stand', 'Other', 'Standing water is forcing pedestrians onto the vehicle lane.', 15.490900, 73.827800, 'Panaji Bus Stand, Goa', 'Medium', 'Unresolved', 'Publicly Live', 'Flooded footpath increases pedestrian conflict with traffic.'),
(28, 2, 'Poor lighting at Banjara Hills junction', 'Poor Lighting', 'The junction has intermittent street lighting after 10 PM.', 17.415600, 78.434700, 'Banjara Hills, Hyderabad', 'Medium', 'Verified', 'Community Verified', 'Intermittent lighting reported at a major junction.'),
(29, 2, 'Suspicious activity near Patna riverfront', 'Suspicious Activity', 'Low-footfall areas near the riverfront have repeated loitering reports.', 25.594100, 85.137600, 'Gandhi Ghat, Patna', 'High', 'Unresolved', 'Publicly Live', 'Loitering reported in a low-footfall riverfront area.'),
(30, 2, 'Safe assistance point near Ernakulam junction', 'Safe Haven', 'Open pharmacy and police help desk available near the station.', 9.981600, 76.299900, 'Ernakulam Junction, Kochi', 'Low', 'Verified', 'Authority Verified', 'Verified public assistance point near a transport hub.'),
(31, 2, 'Poor lighting near Guwahati market', 'Poor Lighting', 'Several lamps along the market approach road are not working.', 26.144500, 91.736200, 'Fancy Bazaar, Guwahati', 'Medium', 'Unresolved', 'Publicly Live', 'Market approach road has reduced visibility at night.'),
(32, 2, 'Isolated road near Bhubaneswar park', 'Isolated Area', 'The park boundary road has limited lighting and sparse pedestrian movement.', 20.296100, 85.824500, 'Janata Maidan, Bhubaneswar', 'Low', 'Unresolved', 'Publicly Live', 'Sparse park boundary road needs additional route awareness.'),
(33, 2, 'Harassment concern near Indore square', 'Harassment', 'Commuters reported repeated unwanted remarks near the late-night food stalls.', 22.719600, 75.857700, 'Vijay Nagar, Indore', 'High', 'Under Review', 'Unverified', 'Repeated harassment concern near late-night food stalls.'),
(34, 2, 'Broken CCTV near Ranchi bus depot', 'Broken CCTV', 'The depot entrance camera has been offline for several days.', 23.344100, 85.309600, 'Ranchi Bus Depot', 'Medium', 'Unresolved', 'Publicly Live', 'Bus depot entrance surveillance is unavailable.'),
(35, 2, 'Flooded lane near Coimbatore junction', 'Other', 'Rainwater has blocked the designated pedestrian lane.', 11.016800, 76.955800, 'Gandhipuram, Coimbatore', 'Medium', 'Unresolved', 'Publicly Live', 'Flooding has blocked the marked pedestrian lane.'),
(36, 2, 'Poor lighting near Nagpur metro entrance', 'Poor Lighting', 'The approach lane to the metro entrance has several dark patches.', 21.145800, 79.088200, 'Sitabuldi, Nagpur', 'Medium', 'Verified', 'Community Verified', 'Dark patches reported along a metro approach lane.'),
(37, 2, 'Suspicious activity near Visakhapatnam beach road', 'Suspicious Activity', 'Loitering has been reported near the quieter beach road after 10 PM.', 17.686800, 83.218500, 'Beach Road, Visakhapatnam', 'Medium', 'Unresolved', 'Publicly Live', 'Late-night loitering reported near a quiet beach road.'),
(38, 2, 'Safe assistance point near Mysuru palace', 'Safe Haven', 'Tourist assistance booth and open security desk available nearby.', 12.305200, 76.655200, 'Mysuru Palace Road', 'Low', 'Verified', 'Authority Verified', 'Verified assistance location for visitors and commuters.'),
(39, 2, 'Poor lighting near Varanasi ghat road', 'Poor Lighting', 'The connecting lane between the ghat and main road is dim after evening hours.', 25.317600, 82.973900, 'Assi Ghat Road, Varanasi', 'Medium', 'Unresolved', 'Publicly Live', 'Dim connecting lane reported near a high-footfall tourist area.'),
(40, 2, 'Isolated service road near Raipur stadium', 'Isolated Area', 'The rear service road has sparse traffic and limited lighting.', 21.251400, 81.629600, 'Stadium Service Road, Raipur', 'Low', 'Unresolved', 'Publicly Live', 'Sparse service road requires caution after dark.')
ON CONFLICT (id) DO NOTHING;

SELECT setval('reports_id_seq', (SELECT MAX(id) FROM reports));

-- Additional reports for route, map, filter, and moderation testing
INSERT INTO reports (id, user_id, title, category, description, latitude, longitude, address, severity, status, verification_status, ai_summary) VALUES
(5, 2, 'Harassment near evening market crossing', 'Harassment', 'Multiple commuters reported catcalling near the market crossing after 7 PM.', 28.538700, 77.399500, 'Commercial Junction, Street 4', 'High', 'Unresolved', 'Publicly Live', 'Repeated harassment reports require increased awareness on this corridor.'),
(6, 2, 'Streetlight outage by community park', 'Poor Lighting', 'Two lights beside the park entrance have been out for several nights.', 28.532900, 77.386800, 'Community Park Gate, Sector 11', 'Medium', 'Unresolved', 'Publicly Live', 'Low visibility reported near the park entrance.'),
(7, 2, 'Suspicious loitering near parking ramp', 'Suspicious Activity', 'Unidentified people have been repeatedly loitering near the basement parking ramp.', 28.545100, 77.394700, 'North Parking Ramp', 'Medium', 'Under Review', 'Unverified', 'Suspicious activity reported around a low-visibility parking entrance.'),
(8, 2, 'Broken CCTV at bus interchange', 'Broken CCTV', 'Camera facing the west platform is not functioning.', 28.533800, 77.403100, 'Sector 13 Bus Interchange', 'High', 'Verified', 'Community Verified', 'Broken surveillance creates a monitoring blind spot.'),
(9, 2, 'Blocked pedestrian shortcut', 'Isolated Area', 'Construction barriers have forced pedestrians into an unlit side lane.', 28.548400, 77.389900, 'Residential Link Road, Sector 15', 'Medium', 'Unresolved', 'Publicly Live', 'Temporary obstruction increases isolation and route risk.'),
(10, 2, 'Safe public pharmacy checkpoint', 'Safe Haven', 'Open pharmacy with staff available to assist commuters late at night.', 28.537900, 77.395800, 'Main Market Pharmacy', 'Low', 'Verified', 'Authority Verified', 'Verified safe public assistance point.'),
(11, 2, 'Flooded underpass walkway', 'Other', 'Standing water covers the eastern pedestrian entrance after rainfall.', 28.526900, 77.389700, 'East Metro Underpass', 'Medium', 'Unresolved', 'Publicly Live', 'Flooding reduces safe pedestrian access.'),
(12, 2, 'Emergency lighting restored', 'Poor Lighting', 'Municipal team restored lighting along the southern footpath.', 28.530500, 77.397100, 'Southern Footpath, Sector 10', 'Low', 'Resolved', 'Authority Verified', 'Lighting issue resolved and retained for historical testing.')
ON CONFLICT (id) DO NOTHING;

SELECT setval('reports_id_seq', (SELECT MAX(id) FROM reports));
