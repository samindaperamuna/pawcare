-- Sample vets
INSERT INTO vets (id, full_name, specialty, experience_years, rating, availability, photo_emoji, bio) VALUES
  (gen_random_uuid(), 'Dr. Emily Chen',   'General Practice · Surgery',  8,  4.9, 'AVAILABLE',   '👩‍⚕️', 'Specialist in general practice and minor surgeries.'),
  (gen_random_uuid(), 'Dr. James Park',   'Dermatology · Internal',      12, 4.8, 'UNAVAILABLE', '👨‍⚕️', 'Expert in skin conditions and internal medicine.'),
  (gen_random_uuid(), 'Dr. Maria Lopez',  'Dentistry · Radiology',       6,  4.7, 'AVAILABLE',   '🧑‍⚕️', 'Dental specialist with radiology expertise.'),
  (gen_random_uuid(), 'Dr. Sophie Turner','Exotic Animals · General',    4,  4.6, 'ON_LEAVE',    '👩‍⚕️', 'Exotic animal specialist.');

-- Vet schedules (Mon-Fri for Emily Chen)
INSERT INTO vet_schedules (vet_id, day_of_week, start_time, end_time, slot_duration_minutes)
SELECT v.id, dow, '09:00', '17:00', 30
FROM vets v, unnest(ARRAY['MONDAY','TUESDAY','WEDNESDAY','THURSDAY','FRIDAY']) AS dow
WHERE v.full_name = 'Dr. Emily Chen';
