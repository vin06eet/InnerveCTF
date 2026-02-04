-- Updated Systems Trek Questions for InnerveCTF
-- Replace the existing Systems questions with these

-- First, delete existing Systems questions
DELETE FROM public.questions WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Systems');

-- SYSTEMS TREK - Bronze League Questions
INSERT INTO public.questions (trek_id, league_id, question_text, answer, points, difficulty, display_order) VALUES
((SELECT id FROM public.treks WHERE name = 'Systems'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Systems') AND name = 'Bronze'),
 'The Blink Experiment - Five individuals participated in a silent logical experiment where answers were communicated using blinks. Using the constraints provided, reconstruct the blink matrix, derive a helper string, and extract the final flag using pointer traversal. All detailed instructions are provided in the attached file. The flag format is IET{...}', 'IET{sh3rl0ck_init_$can}', 300, 'easy', 1),

((SELECT id FROM public.treks WHERE name = 'Systems'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Systems') AND name = 'Gold'),
 'TCP Configuration Analysis - Noctyx Corp operates a custom internal service that receives configuration data over TCP. Analyse the provided packet capture and recover the exact configuration string that was acknowledged by the server.', 'IET{$y$tem_depth_curl}', 400, 'hard', 2),

((SELECT id FROM public.treks WHERE name = 'Systems'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Systems') AND name = 'Bronze'),
 'Two Folders Puzzle - Two folders, two halves, two pieces of the puzzle. For the first, do not believe all that you see. Not everything is what it claims to be. As for the second, solve the clues to find your key. Unlock what''s secret to reveal what you seek.', 'IET{tr@ce_shift_detected}', 300, 'easy', 3),

((SELECT id FROM public.treks WHERE name = 'Systems'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Systems') AND name = 'Bronze'),
 'Layer Analysis Challenge - Look beyond the layers and into the depths. There is more to me than meets the eye. "The clues are everywhere. You just need to know where to look." Use the lock to check the key. Use the key to unlock your secret.', 'IET{unm@pped_node$_open}', 250, 'easy', 4),

((SELECT id FROM public.treks WHERE name = 'Systems'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Systems') AND name = 'Bronze'),
 'Protocol 6 Challenge - Protocol 6 Chaos aligned becomes order. Perfection is a lie. The name is the question. The time is the answer. Are you watching?', 'IET{rule$_d3lt@_seen}', 350, 'easy', 5),

((SELECT id FROM public.treks WHERE name = 'Systems'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Systems') AND name = 'Bronze'),
 'Eryndor Kael Investigation - A Name That Refused to Die. Noctyx Corp does not log intrusions. It logs participants. While tracing anomalies deep within Noctyx''s inner engine, Sherlock uncovers a recurring author tag: Eryndor Kael. The key to unlocking it lies in uncovering who Eryndor Kael really is.', 'IET{core_$ignal_bend}', 400, 'easy', 6),

((SELECT id FROM public.treks WHERE name = 'Systems'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Systems') AND name = 'Bronze'),
 'Revelist Company Trace - Sherlock''s audit uncovers a company whose public identity no longer exists—only its echoes remain. Trace the firm that absorbed Revelist, then walk its archived halls. Count where it once stood. The first door''s code unlocks what memory hides.', 'IET{c0re_re@lm_w@rping}', 450, 'easy', 7),

((SELECT id FROM public.treks WHERE name = 'Systems'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Systems') AND name = 'Bronze'),
 'Hidden Image Data - What appears to be a harmless image carries more than it shows. Hidden data leaks through the lowest layers, revealing a misplaced key. That key unlocks something appended but never acknowledged. Reverse it, and the system finally speaks.', 'IET{u$er_state_shift}', 250, 'easy', 8);

-- SYSTEMS TREK - Silver League Questions
INSERT INTO public.questions (trek_id, league_id, question_text, answer, points, difficulty, display_order) VALUES
((SELECT id FROM public.treks WHERE name = 'Systems'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Systems') AND name = 'Silver'),
 'Elevator Logs Mystery - The elevator logs insisted it stopped on every floor, yet Sherlock remembered only the hum between them. Noctyx''s dashboards glowed with reassuring symmetry, but the reflections in the glass lagged by half a second. Use the link provided: https://github.com/accioFlag/huntRepo', 'IET{inner_l@y3r_glitch}', 250, 'medium', 1),

((SELECT id FROM public.treks WHERE name = 'Systems'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Systems') AND name = 'Silver'),
 'Remote Node Timing Attack - Incident Report: Remote Node 02:47 AM. A remote monitoring node went silent. Not offline. Not crashed. Still accepting input. But it never responds. "If you can''t talk back, you still have timing." Recover the hidden key.', 'IET{r3turn_p@th_broken}', 400, 'medium', 2),

((SELECT id FROM public.treks WHERE name = 'Systems'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Systems') AND name = 'Silver'),
 'Project Mnemosyne Forensics - Project Mnemosyne is a multi-layered forensics challenge starting with a JPEG artifact. Participants must perform file carving, decode a hidden hex color password, and crack a protected PDF. The trail leads to a Git repository where forensic log analysis reveals a Brainfuck encoded flag.', 'IET{3ch0_feedback_r1ng}', 300, 'medium', 3),

((SELECT id FROM public.treks WHERE name = 'Systems'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Systems') AND name = 'Silver'),
 'Hidden Pattern Analysis - Hidden Pattern Challenge - Analyze the provided data to uncover the hidden pattern and extract the flag.', 'IET{hidden_p@tt3rn_wake}', 350, 'medium', 4);
-- SYSTEMS TREK - Gold League Questions
INSERT INTO public.questions (trek_id, league_id, question_text, answer, points, difficulty, display_order) VALUES
((SELECT id FROM public.treks WHERE name = 'Systems'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Systems') AND name = 'Gold'),
 'Noctyx Engine Investigation - Noctyx Corp wasn''t breached — it was accessed as intended. During a quiet audit, Sherlock uncovers traces of an unseen engine operating beneath the company''s systems, altering meaning without changing appearance. One service that draws attention fetches only an image. This is only the first layer.', 'IET{3ng1ne_intr0_$ignal}', 400, 'hard', 1),

((SELECT id FROM public.treks WHERE name = 'Systems'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Systems') AND name = 'Gold'),
 'Cipher Note Decryption - The first anomaly surfaces as a simple ciphered note recovered from logs: "Gur cnffjbeq vf: onfr64_vf_abg_rapelcgvba". Decrypt it to uncover a misleading truth that points deeper into the system. What follows is not encryption—but a warning disguised as one.', 'IET{surf@ce_d@t@_st@ble}', 400, 'hard', 2),

((SELECT id FROM public.treks WHERE name = 'Systems'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Systems') AND name = 'Gold'),
 'Silent Traversal Audit - Silent Traversal. Noctyx Corp was not breached. Every action was authorized. A shadow investor, known only as the Backer, commissioned a silent audit of the company''s most sensitive systems. At the core of the system, one truth emerged: The Backer was never protecting secrets. He was guiding their escape.', 'IET{$ilent_circuit_rise}', 400, 'hard', 3),

((SELECT id FROM public.treks WHERE name = 'Systems'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Systems') AND name = 'Gold'),
 'Echo Compliance Analysis - The Echo That Passed Compliance. Deep within Noctyx Corp''s infrastructure lies a layer few ever acknowledge. During a routine archival sweep, an anomaly surfaced. Your objective is to engage with the artifact exactly as the system did—without force, without intrusion.', 'IET{l0gic_thre@d_f0l8}', 450, 'hard', 4),

((SELECT id FROM public.treks WHERE name = 'Systems'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Systems') AND name = 'Gold'),
 'Digital Forensics Lab Binary - 221B Baker Street — Digital Forensics Lab. Inspector Lestrade recovered a suspicious Linux binary from the laptop of a missing cryptography student. Holmes believes the deception lies not in the final result, but in the process itself. Analyze the provided hex data.', 'IET{gh0$t_me$$@ge_ping}', 400, 'hard', 5);
