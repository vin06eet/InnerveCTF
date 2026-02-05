-- Updated Systems Trek Questions for InnerveCTF
-- Replace the existing Systems questions with these

-- First, delete existing Systems questions
DELETE FROM public.questions WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Systems');

-- SYSTEMS TREK - Bronze League Questions
INSERT INTO public.questions (trek_id, league_id, question_text, answer, points, difficulty, display_order) VALUES
((SELECT id FROM public.treks WHERE name = 'Systems'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Systems') AND name = 'Bronze'),
 '"The Blink Experiment
Five individuals participated in a silent logical experiment where answers were communicated using blinks.

Using the constraints provided, reconstruct the blink matrix, derive a helper string, and extract the final flag using pointer traversal.

All detailed instructions are provided in the attached file.

The flag format is IET{...}"
https://drive.google.com/file/d/11yFthY29vHkJgD7-L2b7Wk1ESIvKkaKh/view?usp=drive_link', 'IET{sh3rl0ck_init_$can}', 300, 'easy', 1),

((SELECT id FROM public.treks WHERE name = 'Systems'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Systems') AND name = 'Gold'),
'TCP Configuration Analysis - Noctyx Corp operates a custom internal service that receives configuration data over TCP. Analyse the provided packet capture and recover the exact configuration string that was acknowledged by the server.
https://drive.google.com/file/d/1JKxBK_g_vYbK0jzmcqdYUv-4eOa2qMnk/view?usp=sharing', 'IET{3ng1ne_intr0_$ignal}', 400, 'hard', 2),

((SELECT id FROM public.treks WHERE name = 'Systems'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Systems') AND name = 'Bronze'),
 '"Two folders, two halves, two pieces of the puzzle
For the first, do not believe all that you see
Not everything is what it claims to be
As for the second, 
Solve the clues to find your key
Unlock what’s secret to reveal what you seek
NOTE:Flag format: IET{}"
https://drive.google.com/drive/folders/1_UxXtJDNg7h9bcb3udhl12J0cxGc1Au-?usp=drive_link', 'IET{tr@ce_shift_detected}', 300, 'easy', 3),

((SELECT id FROM public.treks WHERE name = 'Systems'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Systems') AND name = 'Bronze'),
 '"Look beyond the layers and into the depths
There is more to me than meets the eye
“The clues are everywhere
You just need to know where to look”
Use the lock to check the key
Use the key to unlock your secret
NOTE: Flag format throughout: IET{}"
https://drive.google.com/drive/folders/1V1tJiIMlX7bcALqyH_Y3BDttc-VFxijR?usp=drive_link', 'IET{unm@pped_node$_open}', 250, 'easy', 4),

((SELECT id FROM public.treks WHERE name = 'Systems'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Systems') AND name = 'Bronze'),
'Protocol 6 Challenge - Protocol 6 Chaos aligned becomes order. Perfection is a lie. The name is the question. The time is the answer. Are you watching?
https://drive.google.com/drive/folders/1Q8-xgwyRxmBopnrq4ruo_pcU3s22CDgs?usp=sharing', 'IET{rule$_d3lt@_seen}', 350, 'easy', 5),

((SELECT id FROM public.treks WHERE name = 'Systems'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Systems') AND name = 'Bronze'),
 '
A Name That Refused to Die 

Noctyx Corp does not log intrusions. 
It logs participants. 

Every system audit is signed. 
Every signature belongs to someone who once existed—at least on paper. 

While tracing anomalies deep within Noctyx’s inner engine, Sherlock uncovers a recurring 
author tag embedded in multiple access trails. The name does not appear in employee records, 
vendor databases, or public filings. 
Yet it appears with unsettling consistency— 
attached to cleanup routines, refinement jobs, and silent approvals. 

Eryndor Kael. 

The name leaves no footprint inside Noctyx Corp. 
But in this system, absence is rarely accidental. 
Sherlock suspects the signature was never meant to remain hidden. 
It was meant to be discovered—somewhere else. 

A password-protected ZIP file has been recovered alongside the logs. 
The key to unlocking it lies in uncovering who Eryndor Kael really is. 
Begin where identities are voluntarily exposed. 

The flag is of the format IET{…}
 
Table1
 
 	
A Name That Refused to Die 

Noctyx Corp does not log intrusions. 
It logs participants. 

Every system audit is signed. 
Every signature belongs to someone who once existed—at least on paper. 

While tracing anomalies deep within Noctyx’s inner engine, Sherlock uncovers a recurring 
author tag embedded in multiple access trails. The name does not appear in employee records, 
vendor databases, or public filings. 
Yet it appears with unsettling consistency— 
attached to cleanup routines, refinement jobs, and silent approvals. 

Eryndor Kael. 

The name leaves no footprint inside Noctyx Corp. 
But in this system, absence is rarely accidental. 
Sherlock suspects the signature was never meant to remain hidden. 
It was meant to be discovered—somewhere else. 

A password-protected ZIP file has been recovered alongside the logs. 
The key to unlocking it lies in uncovering who Eryndor Kael really is. 
Begin where identities are voluntarily exposed. 

The flag is of the format IET{…}
Turn on screen reader support
 
To enable screen reader support, press Ctrl+Alt+Z To learn about keyboard shortcuts, press Ctrl+slashAradhya Mohapatra has joined the document.
https://drive.google.com/drive/folders/1HwTJAZKfHDVkaCI30uyrIWJ9AsfXQ5Rt?usp=sharing', 'IET{core_$ignal_bend}', 400, 'easy', 6),

((SELECT id FROM public.treks WHERE name = 'Systems'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Systems') AND name = 'Bronze'),
 '"Sherlock’s audit uncovers a company whose public identity no longer exists—only its echoes remain.
Trace the firm that absorbed Revelist, then walk its archived halls.
Count where it once stood.
The first door’s code unlocks what memory hides.
Shift truth by presence to reveal the core.
https://drive.google.com/file/d/1eGOqYq3UCuirT9TeIapzAwH0Q3oEnBxE/view?usp=sharing', 'IET{c0re_re@lm_w@rping}', 450, 'easy', 7),

((SELECT id FROM public.treks WHERE name = 'Systems'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Systems') AND name = 'Bronze'),
 '"What appears to be a harmless image carries more than it shows.
Hidden data leaks through the lowest layers, revealing a misplaced key.
That key unlocks something appended but never acknowledged.
Reverse it, and the system finally speaks."
https://drive.google.com/file/d/1eGOqYq3UCuirT9TeIapzAwH0Q3oEnBxE/view?usp=sharing', 'IET{u$er_state_shift}', 250, 'easy', 8);

-- SYSTEMS TREK - Silver League Questions
INSERT INTO public.questions (trek_id, league_id, question_text, answer, points, difficulty, display_order) VALUES
((SELECT id FROM public.treks WHERE name = 'Systems'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Systems') AND name = 'Silver'),
 'The elevator logs insisted it stopped on every floor, yet Sherlock remembered only the hum between them, a pause where time felt compressed and mislabeled. Somewhere above accounting and below compliance, a printer exhaled blank pages that smelled faintly of ozone, as if ideas had been erased moments before becoming real. Noctyx’s dashboards glowed with reassuring symmetry, but the reflections in the glass lagged by half a second, smiling after the faces had gone still. An internal memo congratulated everyone for an improvement no one could define, signed by a department that no longer existed, timestamped tomorrow. When Sherlock finally closed the terminal, the system politely thanked him for his contribution—and archived the thank-you as a memory he was certain he had never had. Use the link provided 
https://github.com/accioFlag/huntRepo', 'IET{inner_l@y3r_glitch}', 250, 'medium', 1),

((SELECT id FROM public.treks WHERE name = 'Systems'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Systems') AND name = 'Silver'),
 '
Systems Final Sheet

100%
H10

Challenge 2: Return Path Broken

Track: Systems

Incident Log — 02:47 AM

The node did not crash.

It did not disconnect.

It did not refuse input.

It simply stopped answering.

Every probe sent to it is acknowledged — politely, silently — and then nothing follows.

No payloads returned.
No diagnostic output.
No error codes.

Just an empty acknowledgment.

The monitoring engineer’s final note, scribbled into the change log before the console went dark:

“If it won’t speak, listen to how long it hesitates.”

Situation

A remote service is still running.

It exposes a single endpoint:

POST http://<host>:8080/ingest?team=<your_team_name>


Every request returns:

204 No Content


No body.
No variation in status.
No obvious leakage.

Yet repeated interaction produces something… inconsistent.

The system reacts.

It just refuses to reply.

Observations

The service does not respond differently in content.

Network captures reveal no hidden headers.

Identical payloads tend to behave consistently.

Different payloads do not always behave the same.

Some requests complete quickly.

Some complete noticeably slower.

The pattern is not random — but it does not appear sequential either.

The node is not malfunctioning.

It is deliberate.

Your Objective

Recover the hidden key embedded within the system.

Flag format:

IET{...}

Operational Notes

The endpoint only accepts POST requests.

A team parameter must be present.

The response body will never contain the answer.

The node does not transmit secrets.

It only consumes input.

It always acknowledges.

It never speaks.

If nothing is being returned…

ask yourself what is being given.

Time, after all, is still observable.

And sometimes silence carries structure.
 
Table1
 
 	
Challenge 2: Return Path Broken

Track: Systems

Incident Log — 02:47 AM

The node did not crash.

It did not disconnect.

It did not refuse input.

It simply stopped answering.

Every probe sent to it is acknowledged — politely, silently — and then nothing follows.

No payloads returned.
No diagnostic output.
No error codes.

Just an empty acknowledgment.

The monitoring engineer’s final note, scribbled into the change log before the console went dark:

“If it won’t speak, listen to how long it hesitates.”

Situation

A remote service is still running.

It exposes a single endpoint:

POST http://<host>:8080/ingest?team=<your_team_name>


Every request returns:

204 No Content


No body.
No variation in status.
No obvious leakage.

Yet repeated interaction produces something… inconsistent.

The system reacts.

It just refuses to reply.

Observations

The service does not respond differently in content.

Network captures reveal no hidden headers.

Identical payloads tend to behave consistently.

Different payloads do not always behave the same.

Some requests complete quickly.

Some complete noticeably slower.

The pattern is not random — but it does not appear sequential either.

The node is not malfunctioning.

It is deliberate.

Your Objective

Recover the hidden key embedded within the system.

Flag format:

IET{...}

Operational Notes

The endpoint only accepts POST requests.

A team parameter must be present.

The response body will never contain the answer.

The node does not transmit secrets.

It only consumes input.

It always acknowledges.

It never speaks.

If nothing is being returned…

ask yourself what is being given.

Time, after all, is still observable.

And sometimes silence carries structure.
https://drive.google.com/file/d/1wTKJJ-YFURYHgXfgvmtgxZUeQMcY7M1o/view?usp=drive_link
', 'IET{r3turn_p@th_broken}', 400, 'medium', 2),

((SELECT id FROM public.treks WHERE name = 'Systems'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Systems') AND name = 'Silver'),
'Project Mnemosyne is a multi-layered forensics challenge starting with a JPEG artifact. Participants must perform file carving, decode a hidden hex color password, and crack a protected PDF. The trail leads to a Git repository where forensic log analysis reveals a Brainfuck encoded flag hidden within a specific commit.
https://drive.google.com/file/d/15jWxeEvdVem74Y12byJNSkQGoNS3LWe3/view?usp=sharing', 'IET{3ch0_feedback_r1ng}', 300, 'medium', 3),

((SELECT id FROM public.treks WHERE name = 'Systems'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Systems') AND name = 'Silver'),
 'Hidden Pattern Analysis - Hidden Pattern Challenge - Analyze the provided data to uncover the hidden pattern and extract the flag.', 'IET{hidden_p@tt3rn_wake}', 350, 'medium', 4);
-- SYSTEMS TREK - Gold League Questions
INSERT INTO public.questions (trek_id, league_id, question_text, answer, points, difficulty, display_order) VALUES
((SELECT id FROM public.treks WHERE name = 'Systems'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Systems') AND name = 'Gold'),
 '"Noctyx Corp wasn’t breached — it was accessed as intended. During a quiet audit, Sherlock uncovers traces of an unseen engine operating beneath the company’s systems, altering meaning without changing appearance. One service that draws attention fetches only an image. Nothing more, at least on the surface.

But the engine refines everything that passes through it. What appears unchanged may carry something hidden, and what is uncovered may lead further than expected. This is only the first layer."
https://drive.google.com/file/d/1JKxBK_g_vYbK0jzmcqdYUv-4eOa2qMnk/view?usp=sharing', 'IET{3ng1ne_intr0_$ignal}', 400, 'hard', 1),

((SELECT id FROM public.treks WHERE name = 'Systems'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Systems') AND name = 'Gold'),
 '"The first anomaly surfaces as a simple ciphered note recovered from logs:
“Gur cnffjbeq vf: onfr64_vf_abg_rapelcgvba”
Decrypt it to uncover a misleading truth that points deeper into the system.
What follows is not encryption—but a warning disguised as one."
https://drive.google.com/drive/folders/1ELuhn2_0U45Az4iVJXLfKfimAx4aI5jT?usp=sharing', 'IET{surf@ce_d@t@_st@ble}', 400, 'hard', 2),

 ((SELECT id FROM public.treks WHERE name = 'Systems'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Systems') AND name = 'Silver'),
 'Noctyx Corp operates a custom internal service that receives configuration data over TCP. 
The development team maintains a strict belief: “If the client sends data successfully and the TCP connection closes cleanly, the server must have received it.” 
During a routine internal audit, a network analyst captures a TCP session between an internal client and a 
backend service. The client claims it transmitted a sensitive configuration string without any errors. 
At first glance, the capture looks perfectly normal: 
->The TCP connection is established successfully 
->Data is transmitted without retransmissions 
->Sequence numbers remain continuous 
->The connection terminates gracefully 
However, the backend application later reports: 
“Only a specific portion of the transmitted data was accepted.” 
Additional Info: 
The backend service does not immediately interpret all incoming bytes as valid configuration data. 
Preliminary input may be received and buffered at the transport layer, but ignored at the application level. 
At Noctyx Corp, data is considered real only if it is acknowledged and logically accepted. 
Anything else — even if transmitted successfully — is treated as if it never existed. 
 
Objective: 
Analyse the provided packet capture and recover the exact configuration string that was acknowledged by 
the server. 
Files Provided: missing_ack.pcap 
Flag Format: 
Return the answer in curly braces, preceded by IET
https://drive.google.com/drive/folders/1eZLJsz_z_uPNX0HBHe4UKiijxm3wt2Gm?usp=sharing', 'IET{surf@ce_d@t@_st@ble}', 400, 'hard', 2),


((SELECT id FROM public.treks WHERE name = 'Systems'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Systems') AND name = 'Gold'),
 '" 
         
Silent Traversal

Noctyx Corp was not breached.
Every action was authorized. Every path permitted.
A shadow investor, known only as the Backer, commissioned a silent audit of the company’s most sensitive systems. The auditor followed approved routes and trusted structures, yet uncovered inconsistencies that should not exist.
Paths shifted when retraced.
Records told conflicting stories.
Data appeared that was never written.
At the core of the system, one truth emerged:
The Backer was never protecting secrets.
He was guiding their escape.
What remains are a few recovered artifacts.
They are intentional.
Follow them."
https://drive.google.com/drive/folders/1c9GjlKglEsFEF5MODxpAxFju4zkIzRD8?usp=sharing', 'IET{$ilent_circuit_rise}', 400, 'hard', 3),

((SELECT id FROM public.treks WHERE name = 'Systems'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Systems') AND name = 'Gold'),
 '"I The Echo That Passed Compliance

Deep within Noctyx Corp’s infrastructure lies a layer few ever acknowledge. It is not hidden by firewalls or locked behind privileges—it exists because it was allowed to exist. Data passes through it every cycle, refined, normalized, and released back into the system without question. 
During a routine archival sweep, an anomaly surfaced. 
Not an alert. 
Not a failure. 
Just a fragment that refused to settle. 
It arrived bearing legitimate signatures and conformed to every requirement placed upon it. The refinement engine processed it without hesitation, reporting success at every stage. Yet traces of intent lingered—subtle, persistent, and unaccounted for. 

Embedded within the artifact is a sequence that behaves less like stored information and more like a memory that survived erasure. Its surface tells one story. Its existence suggests another. 

The fragment does not announce itself. 
It does not resist inspection. 
It simply waits. 


The Task 

Your objective is to engage with the artifact exactly as the system did—without force, without 
intrusion. Observe what remains after compliance. Interpret what was shaped, not removed. 
Those who understand the language of machines will recognize the echo left behind. 
When the meaning becomes clear, give voice to the institution that represents advancement, 
innovation, and the pursuit of engineered knowledge. 


Flag Format 

Submit your result in the following format:IET{…}"
https://drive.google.com/drive/folders/1jOM1_fD9LPAP9q6KbkISaN-L1d6mlcTb?usp=sharing', 'IET{l0gic_thre@d_f0l8}', 450, 'hard', 4),

((SELECT id FROM public.treks WHERE name = 'Systems'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Systems') AND name = 'Gold'),
 '" 
         

221B Baker Street — Digital Forensics Lab
“When you have eliminated the obvious encryption, whatever remains — however obfuscated —
must be the truth.”
— Sherlock Holmes
Case Background
Inspector Lestrade recovered a suspicious Linux binary from the laptop of a missing cryptography student.
The program claims to implement a ten-round encryption algorithm, loosely inspired by AES.
Upon closer examination, Mr. Holmes expressed doubt.
“This cipher behaves oddly, Watson,” he observed.
“The message is not where it claims to be — but where it momentarily reveals itself.”
The binary performs repeated rounds on its input, ultimately producing output that appears meaningless.
Holmes believes the deception lies not in the final result, but in the process itself.
Lestrade sent the following telegram : “this is what I obtained by investigating his desk notes, see if it
makes any sense to you :
fc b2 90 c6 f8 df ed 95 91 e2 e3 8b a5 8a 94 a2 fa e1 f3 e3 e3 e4 e5 c3 d6 cc 8e ea ec e4 d2 9f ”"
https://drive.google.com/file/d/1dh9Ox5ceBP_ydqFeDoYtqO26tqnbJ4K_/view?usp=drive_link', 'IET{gh0$t_me$$@ge_ping}', 400, 'hard', 5);

-- SYSTEMS TREK - Silver League Questions (additional)
INSERT INTO public.questions (trek_id, league_id, question_text, answer, points, difficulty, display_order) VALUES

((SELECT id FROM public.treks WHERE name = 'Systems'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Systems') AND name = 'Silver'),
 '"Noctyx Corp is never truly silent.
Beneath its official systems runs an invisible network—one that communicates not with messages, but with outcomes. Every action, every process, every internal simulation leaves behind a tiny signal. To an ordinary auditor, they look like meaningless logs. To Sherlock, they are a language.
The Backer has contacted him again.
This time the request is unusual:
 “Observe the simulations. Translate the results. Send them to me exactly as they appear.”
No explanation. No context. Only data.

Inside Noctyx’s testing environment, a recurring experiment takes place.
Two autonomous agents—Atlas and Byron—are made to process a sequence of encrypted data packets. The packets are arranged in a straight line, each requiring a known amount of time to decode.
The rules of the simulation are strict:
There are n packets placed in a row.
Atlas begins decoding from the leftmost packet and moves right.
Byron begins decoding from the rightmost packet and moves left.
Both agents work at identical speed.
As soon as an agent finishes one packet, they immediately begin the next on their side.
They cannot pause, abandon a packet, or work on two at once.
If both attempt to begin the same packet at the exact same moment, protocol dictates that Byron politely yields it to Atlas.
When all packets are processed, the system records who handled more.
But Noctyx never stores this result in plain text.
Instead, each simulation produces a single-character transmission:
‘.’ – if Atlas processed more packets
‘-’ – if Byron processed more packets
‘ ‘ (a single space) – if they processed an equal number
These characters are silently chained together, forming an encrypted message understood only by those who know how to interpret it.
Sherlock has been given raw simulation logs.
 He must analyze each one and convert it into the correct transmission symbol.
Your job is to help him.

The first line contains a single integer t – the number of simulations Sherlock must analyze.
For each simulation:
A line containing an integer n – the number of packets.
A line containing n integers, where the i-th integer represents the time required to decode the i-th packet.
For each test case, print exactly one character:
‘.’ → if Atlas decodes more packets
‘-’ → if Byron decodes more packets
‘ ‘ (a single space)→ if both decode the same number


Each character must be printed preserving order.

Sherlock stares at the growing string of dots, dashes, and spaces.
A message is forming.
He does not yet know what it means—but he knows one thing for certain:
The Backer is not interested in who wins these simulations.
Only in the pattern they leave behind."
https://docs.google.com/document/d/1gsKNbYPNAu6HpgvAJqT0N6M6BepZIGRFKWgUDGNld-Q/edit?tab=t.0', 'IET{gh0$t_me$$@ge_ping}', 400, 'hard', 5);