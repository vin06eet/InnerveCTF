-- Dev Trek Bronze League Questions for InnerveCTF
-- Bronze League Questions

-- First, delete existing Dev Bronze questions if any
DELETE FROM public.questions 
WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Dev') 
AND league_id = (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Dev') AND name = 'Bronze');

-- DEV TREK - Bronze League Questions
INSERT INTO public.questions (trek_id, league_id, question_text, answer, points, difficulty, display_order) VALUES
((SELECT id FROM public.treks WHERE name = 'Dev'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Dev') AND name = 'Bronze'),
 'Internal Access Portal - In a city run by systems, every service looks perfect on the surface—clean UI, neat workflows, reassuring messages. This challenge is one of those systems. You are given access to an Internal Access Portal used to manage user authorization states across the network. It appears well-designed: users can request role changes through a formal workflow, requests show up on a status page, and sensitive actions seem guarded by warnings and "pending review" indicators. But the portal is part of the larger city-wide machine Sherlock is auditing—a system that doesn''t just enforce rules, it quietly tests them. Your task is to behave like an auditor who doesn''t trust appearances: follow the portal''s intended workflow, observe what the UI claims is happening, verify what the backend is actually doing, and identify the subtle point where the system''s "perfect behavior" breaks. Objective: Obtain admin-level access and retrieve the flag from the Admin module. https://github.com/md25052007/web-ctf-internal-portal', 
 'IET{th3_p@tt3rn_0pt1m1z3d_hum@n}', 125, 'easy', 1),

((SELECT id FROM public.treks WHERE name = 'Dev'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Dev') AND name = 'Bronze'),
 'The city is governed by code clean, efficient, and unyielding. A new internal service promises perfect order, complete with a restricted developer panel accessible only to administrators. On the surface, everything works as intended. Roles are enforced. Tokens are trusted. Access is controlled. Or so it seems. You''ve been tasked with auditing this system. The answers aren''t hidden in one place, but in how the application trusts its own rules. Somewhere in that trust is a flaw. Objective: Analyze the provided application, bypass the dev panel''s access controls, and retrieve the flag. Read the code carefully. The system believes it knows who you are. https://drive.google.com/drive/folders/1-Gq-8cDcbRnAh9KRC0u-xnMq4o7stMqA?usp=sharing', 
 'IET{broken_dev_panels_are_dangerous}', 150, 'easy', 2),

((SELECT id FROM public.treks WHERE name = 'Dev'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Dev') AND name = 'Bronze'),
 'Case_221B - A new system has quietly taken control of the city''s network. Its behavior is flawless—too flawless. Sherlock, a developer known for spotting patterns others miss, was asked to audit it. The code is clean, the rules precise, yet something beneath the logic feels wrong. Logs repeat. Decisions echo. The system doesn''t just enforce order—it tests it. Among the recovered files are notes referencing the Enigma machine, a cipher built on rotating wheels and mirrored logic, where understanding the mechanism is the key to revealing meaning. The materials provided are deliberate. Every symbol, every repetition, and every constraint exists for a reason. Study what''s been left behind. Understand the machine being used. Decode the message hidden within the system. The final answer remains locked—waiting for someone who can think beyond the obvious. Folder - Google Drive', 
 'IET{th3_$yst3m_r3j3ct3d_unkn0wn$}', 175, 'easy', 3),

((SELECT id FROM public.treks WHERE name = 'Dev'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Dev') AND name = 'Bronze'),
 '221B Baker Street, London - Present Day. My dear fellow investigators, A most singular case has been brought to my attention by Inspector Lestrade. We have intercepted a suspicious network signal precisely at 06:12:05. The timing cannot be mere coincidence. I have traced the signal to a remote server. The circumstances are most intriguing. The server administrator, much like a mechanical man, seems to follow strict protocols. A Note from Sherlock Holmes: "This is no ordinary website, my dear Watson. The administrator was clever—perhaps too clever. He has attempted to hide his tracks, but he forgot the first rule of the digital age: even robots must follow the rules of the house. Start your investigation where the automated crawlers are forbidden to go. Remember, the server whispers its secrets in the headers, not just the body. What appears elementary may prove to be most enlightening indeed." The Evidence: I have isolated the target for your inspection. Tread carefully, for it is a trap for the unwary. Target Location: https://ctf-web-sec-usiz.vercel.app/', 
 'IET{th3_5yst3m_3xp3ct$_m1$b3h@4v10r}', 225, 'easy', 4),

((SELECT id FROM public.treks WHERE name = 'Dev'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Dev') AND name = 'Bronze'),
 'Sherlock ignored the core engine and watched the city''s public interfaces — the places where people spoke to the system. Hidden in the logs, he found it: XSS scripting is the reflection test layer. To figure his way in, Sherlock didn''t deploy a weapon. It wasn''t just displaying user input. It was using it. Every message became influence. Every reflection shaped emotion. Sherlock injected the marker. The city reacted. Fear spread. Patterns formed. That was the experiment. Not control. Manipulation through trust. When he exposed it, the system didn''t crash. It was abandoned. Because the deadliest code wasn''t malware… It was belief embedded in input. https://ctf-1-73og.onrender.com', 
 'IET{3rr0r$w3r3_cl@$$1f13d_@$_thr3@t$}', 225, 'easy', 5),

((SELECT id FROM public.treks WHERE name = 'Dev'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Dev') AND name = 'Bronze'),
 'Sherlock''s audit of the suspiciously perfect node UIC_77 revealed a high-frequency uplink that whispered of a hidden control; the architects had masked their session credentials using legacy "shift" methods to guard a modern stream cipher payload. The system didn''t just respond—it pressured—but Sherlock noticed the rhythmic pattern of a designer who moved with a certain "Salsa" grace, always completing exactly 20 rounds before the transmission ceased. To penetrate the terminal and restore order, you must decode the legacy shifts to recover the hidden parameters and reverse the dancer''s choreography to unlock the payload hidden within the code. Your mission is to find the hidden string and secure the truth; the flag is in the format IET{...}. https://ietctf0.vercel.app/', 
 'IET{0rd3r_15_3nf0rc3d_n0t_34rn3d}', 225, 'easy', 6),

((SELECT id FROM public.treks WHERE name = 'Dev'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Dev') AND name = 'Bronze'),
 'The city never really slept. Its lights pulsed in predictable patterns, just like the code that kept it alive. A new system had spread across the city''s network—clean architecture, perfect integrations, flawless behavior. Too flawless. You are the auditor indeed the sherlock. A developer by trade, a problem-solver by instinct. When something doesn''t add up, you notice. https://velocity-pipeline-ctf.vercel.app/', 
 'IET{c0ntr0l_p@$$3d_@$_pr0gr3$$}', 225, 'easy', 7),

((SELECT id FROM public.treks WHERE name = 'Dev'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Dev') AND name = 'Bronze'),
 'We''ve got a situation, Detective. Patrol picked up a digital suspect—a binary executable going by the name nervous. We know he''s holding the combination to the syndicate''s safe (the Flag), but we can''t get a word out of him. The guy is... jittery. Pathologically paranoid. The boys in the lab tried the standard interrogation techniques. You know the drill—hook him up to the monitors, trace his movements, see what makes him tick. But the second we try to apply any pressure, he senses it. He shuts down completely. It''s like he has a sixth sense for being watched. Your Assignment: We''re bringing you in because you know how to handle delicate cases. We need that password, but you can''t just drag this guy into the spotlight—he''ll fold instantly. You need to figure out how he knows we''re listening. You have two ways to play this: Read his file (Static Analysis): Don''t talk to him. Just go through his papers while he sleeps. Find the secret without him ever knowing you were there. Brain Surgery (Patching): Go under the hood and cut out the part of him that''s so afraid of the light. Make him talk whether he likes it or not. Evidence Locker: https://drive.google.com/drive/folders/149qqTdVCGoKhpmIbLN5pjeIZVxjcAtbK?usp=sharing', 
 'IET{c0ntr0l_15_u53d_t0_pr0v0k3_ch@05}', 275, 'easy', 8),

((SELECT id FROM public.treks WHERE name = 'Dev'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Dev') AND name = 'Bronze'),
 '"The city never really slept. Its lights pulsed in predictable patterns... until you found this." Sherlock, the audit is complete, and the ''Perfect System'' isn''t as flawless as they claim. Buried deep within the clean architecture and obsessive rules, we found a strange anomaly. It''s an old service, a seemingly innocent "Citizen Record" running on a forgotten node. It looks like a simple test module, but it feels... wrong. The system uses it to maintain a facade of normalcy, but we suspect it''s actually a gateway to the restricted data archives. The safeguards here seem less about protection and more about pressure. The truth is written in code. Can you read between the lines? Target URL: https://ctf.sachethkoushal.tech',
 'IET{fr33_w1ll_f@1l3d_v@l1d@t10n}', 275, 'easy', 9),

((SELECT id FROM public.treks WHERE name = 'Dev'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Dev') AND name = 'Bronze'),
 'The city''s flawless system hides tension in its code. Sherlock, the auditor, uncovers two Docker images moving silently across nodes: aditiaditiaditi/security:latest → The Key Carrier, aditiaditiaditi/vault:latest → The Content Host. The developer tried to erase his trail by deleting the decryption key of a file that contains the secret that unlocks the vault. But he overlooked one truth: Docker''s memory doesn''t forget so easily. Your mission is to recover the decryption key hidden inside security:latest and use it to get the secret to unlock the flag stored in vault:latest. Ensure you have a working Docker setup on your machine. (Refer this for installation: https://docs.docker.com/get-started/introduction/get-docker-desktop/)', 
 'IET{l0g1c_w@$_tr@1n3d_t0_0b3y}', 275, 'easy', 10),

((SELECT id FROM public.treks WHERE name = 'Dev'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Dev') AND name = 'Bronze'),
 'Between the lines - The goal of this audit was supposed to be routine: a simple inspection of the city''s Public Registry at https://ctf-1-virid.vercel.app/. But as Sherlock stared at the search bar, the "clean" interface felt like a thin veil. The system was too responsive, its logic flickering under the pressure of the wrong inputs. In a city where everything is accounted for, this directory seemed strangely desperate to whisper its true structure to anyone who knew how to listen. Deep within the sqlite tables, a hidden classification system waited to be unmapped, as though waiting to reveal itself to the master key.', 
 'IET{cl3@n_$yst3m5_h1d3_d1rty_1nt3nt}', 300, 'easy', 11),

((SELECT id FROM public.treks WHERE name = 'Dev'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Dev') AND name = 'Bronze'),
 'Challenge 1: First Anomaly

Incident Report: Cipher CI – Integrity Drift
Cipher’s internal release pipeline has triggered an anomaly alert.
A production artifact was verified successfully earlier today.
Now?
The same artifact still exists.The signature still exists.The storage bucket is writable.
But something is wrong.
“The artifact hasn’t changed.The signature hasn’t changed.Yet the system no longer trusts it.”— Internal CI Log

Background
Cipher uses an internal S3-compatible object storage bucket:

Bucket: cipher-artifacts
Every deployment requires:
release.bin
release.token
The token is generated internally by the CI minting service.
If a valid (bin, token) pair is detected, a deployment key is issued.

Your Objective
Recover the deployment key.
Final submission format:

IET{your_flag_here}

Resources Provided
You are given:
release.bin
release.token
S3 bucket write access
Token minting endpoint

S3_ENDPOINT = http://localhost:9000
BUCKET = cipher-artifacts
ACCESS_KEY = <provided>
SECRET_KEY = <provided>

MINT_ENDPOINT = http://localhost:8000/ci/mint-token
DEPLOYMENT_KEY_ENDPOINT = http://localhost:8000/ci/deployment-key

Observations
The mint endpoint does not accept arbitrary binaries
The bucket allows overwriting existing objects
The verifier continuously monitors:
release.bin
release.token
If a valid pair is detected → deployment key becomes available

Notes From CI Engineer
“The artifact policy is strict — but not absolute.Only one part may change.Structure matters. Order matters.The token is derived from what you upload.”
https://drive.google.com/file/d/1J2geosKEB1w1s-sviV4AxgjhATnXXEsq/view?usp=drive_link
', 
 'IET{perf3cti0n_1s_th3_f1rst_4n0m@ly}', 300, 'easy', 12);
-- DEV TREK - Silver League Questions
INSERT INTO public.questions (trek_id, league_id, question_text, answer, points, difficulty, display_order) VALUES
((SELECT id FROM public.treks WHERE name = 'Dev'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Dev') AND name = 'Silver'),
 'Assumed Trust - I. Sherlock was asked to audit a system that looked flawless on the surface. The login worked. The dashboard loaded. Everything appeared secure. But nothing behind the screen seemed to ask who he really was. There were no tokens exchanged. No identities verified. Just quiet assumptions—rules that trusted structure over truth. Sherlock stopped clicking and started listening to the system itself. Somewhere beneath the interface, the real conversation was happening. The system doesn''t care who you are — only how you ask. The right method, a quietly trusted internal path, a value that''s encoded and a session that merely exists are enough to make it talk. https://jo-dikhta-hai-woh-nahi-bikhta-hai-qxm2.onrender.com', 
 'IET{m0r@l1ty_15_4_v4r14bl3_und3r_pr3$5ur3}', 300, 'medium', 1),

((SELECT id FROM public.treks WHERE name = 'Dev'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Dev') AND name = 'Silver'),
 'The city never really slept. Its lights pulsed in predictable patterns, just like the code that kept it alive. Sherlock lived in that code. A developer by trade, a problem-solver by instinct, when something didn''t add up, he noticed. A new system had spread across the city''s network. Clean architecture. Perfect integrations. Flawless behavior. Too flawless. The repositories were elegant. Services followed rules obsessively. Yet beneath the logic was tension—logs repeating, decisions echoing, and safeguards that seemed less about protection and more about pressure. The system didn''t just respond to users; it pushed them, waiting to see who would bend. This wasn''t just software. It was a test. Chaos wasn''t a bug. It was the conclusion. https://ctf-web-re.onrender.com', 
 'IET{pr3d1ct1ng_f41lur3_cr34t3$_1t}', 325, 'medium', 2),

((SELECT id FROM public.treks WHERE name = 'Dev'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Dev') AND name = 'Silver'),
 'In the heart of a city where order was a cage, Sherlock discovered the system''s true intent hidden within a shattered mosaic of digital fragments—shards of a distorted QR code recovered from a discarded disk. Reconstructing this visual map reveals a clandestine interface designed for a world where execution leaves no persistent artifacts and memory is a ghost, forcing investigators to focus on the razor-thin boundary where user intent crosses into privileged action. The terminal demands a final verification: a legendary architect of operating systems once argued that true security relies not on observed behavior, but on one specific principle being strictly imposed at every gate, rather than inferred. Identify this foundational principle of security architecture to bypass the control and retrieve the flag in the format IET{...}. https://drive.google.com/drive/folders/1oEPBayMi5L6BNeN0tyNTV2Z2IkYC0yNR?usp=sharing', 
 'IET{r3p3t1t10n_w@$_c@ll3d_l3@rn1ng}', 325, 'medium', 3),

((SELECT id FROM public.treks WHERE name = 'Dev'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Dev') AND name = 'Silver'),
 'Environmental Hazard - Sherlock moved deeper into the city''s internal network, arriving at a modest web tool used by the local overseers https://ctf-2-eight.vercel.app/. It was designed for "convenience"—a simple portal for viewing logs—but to Sherlock, it looked like a containment breach waiting to happen. The architecture felt frantic, a rushed deployment that had left the system''s internal vitals exposed to the open air. In this city, order was the oxygen, yet here, something vital was seeping through the cracks. Fragmented notes suggested a junior architect had failed to seal the system''s most volatile configurations, leaving the raw setup of the city''s control accessible to anyone who knew how to navigate the internal vents. Behind the curtain of this orderly interface lay a toxic spill of data—the kind of spill that could allow a clever observer to rewrite their own standing in the city''s hierarchy.', 
 'IET{th1$_w4$_n3v3r_4b0ut_0rd3r}', 350, 'medium', 4),

((SELECT id FROM public.treks WHERE name = 'Dev'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Dev') AND name = 'Silver'),
 'A fragment of code was pulled from the wreckage of the old network. It seems inert, effectively dead weight in the system. But the checksums are wrong... consistent errors that suggest intent. It''s not broken. It''s waiting. "Some files are not meant to be clicked," Sherlock muttered. "They are meant to be understood." https://ctf-forensics-re.onrender.com', 
 'IET{p30pl3_br34k_f4$t3r_th4n_pr0t0c0l$}', 350, 'medium', 5);

-- DEV TREK - Gold League Questions
INSERT INTO public.questions (trek_id, league_id, question_text, answer, points, difficulty, display_order) VALUES
((SELECT id FROM public.treks WHERE name = 'Dev'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Dev') AND name = 'Gold'),
 'Assumed Trust - II. Sherlock''s first audit revealed something unsettling. The system didn''t protect secrets — it trusted patterns. Headers were enough. Sessions were assumed. Identity was never verified. When Sherlock satisfied those assumptions, the system responded — not with an ending, but with a continuation. The response contained a value. That value wasn''t just a flag. It was a key. Sherlock realized the system expected anyone who truly understood it to reuse what it had already revealed. The decoded flag from Part I must be used as a session to access the next system. If done correctly, you will be redirected to a new challenge. This system is quieter. Just endpoints. https://jo-dikhta-hai-wahi-bikta-hai.onrender.com', 
 'IET{th3_m0d3l_f34r3d_n01$3}', 350, 'hard', 1),

((SELECT id FROM public.treks WHERE name = 'Dev'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Dev') AND name = 'Gold'),
 'The city''s network runs on order now. A newly deployed system has locked itself at the core of everything — a flawless activation protocol, impossible to bypass… or so they claim. Sherlock was called in to audit the mechanism. The interface is simple: a console asking for a 4-part serial key. But nothing in this city is ever that simple. Somewhere inside the system, patterns have been left behind — in code, in structure… even in the image that watches silently in the background. The lock was built to test minds, not passwords. Find the correct serial. Break the activation. Reveal what the system is truly protecting. https://iet-ctf-question.vercel.app/', 
 'IET{f34r_1_th3_0nly_w0rk1ng_d3f3n53}', 375, 'hard', 2),

((SELECT id FROM public.treks WHERE name = 'Dev'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Dev') AND name = 'Gold'),
 'The city''s newest security system doesn''t rely on servers anymore. Its logic was deployed somewhere permanent — a place where code executes exactly as written, and nothing can be quietly erased. Sherlock discovered a vault that demanded three keys. No files to search. No passwords to guess. Only a silent mechanism running beneath the interface, holding secrets inside its state. The creators believed the keys were unreachable. But Sherlock knew: Even the most hidden values leave footprints when they are written into the system itself. Find the three keys. Unlock the Pensieve. Retrieve the flag. https://iet-ctf-question-2.vercel.app/', 
 'IET{l0g5_r3p34t_b3c4u53_th3_pl4n_1$l00p3d}', 400, 'hard', 3),

((SELECT id FROM public.treks WHERE name = 'Dev'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Dev') AND name = 'Gold'),
 'The city''s code pulsed like neon veins — flawless on the surface, but too perfect to trust. Sherlock, the developer‑detective, was called to audit a new system that claimed to restore order. Its repositories were elegant, its services rigid, its safeguards relentless. At the heart of it lay the admin panel, recently migrated to a "more secure" relational database. The lead developer, confident in his work, added a regex input filter so strict that even the most famous SQL keywords are blocked.Trying to use those keywords in the input would lead to "Access Denied" On successful input, the panel greets you with nothing more than: "Hello Admin." Sherlock suspects this isn''t just software — it''s a test. The system hides more than it shows, and the real challenge is not simply to bypass the filter, but to exploit the cracks in its design. Somewhere inside the database lies the admin password (pw), the key to unlocking the secret. To uncover the hidden password, the detective would have to look where most never bother to glance: not at the locks, but at the road they lead through. Can you make it talk? The admin panel can be found here https://ctf-bay.vercel.app/', 
 'IET{ch01c3_3x1$t$_0nly_w1th1n_c0nstr41nt$}', 450, 'hard', 4);
