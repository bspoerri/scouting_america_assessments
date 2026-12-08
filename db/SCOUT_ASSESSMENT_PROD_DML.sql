/*******************************************************************************
  SCOUT ASSESSMENT - PRODUCTION DATA: COUNCILS AND VOLUNTEERS

  SOURCES
    Zone 11 Assessors List 2026                       (volunteers)
    2026 NCAP Assessment Team Assignments 062626      (council numbers,
                                                       experience)
    2026 NCAP Assessment Team Leaders and Camps 121525 (council numbers)

  BEFORE RUNNING
    1. Run SCOUT_ASSESSMENT_DDL.sql to create the schema.
    2. Run this file once, as a script (DBeaver: Alt+X, or
       mysql -u <user> -p < SCOUT_ASSESSMENT_PROD_DML.sql).
    Running it a second time fails on duplicate keys and changes
    nothing.
*******************************************************************************/

USE scout_assessment;

START TRANSACTION;

/*******************************************************************************
  1. COUNCIL
*******************************************************************************/
INSERT INTO council (council_num, council_name) VALUES
    ( 66, 'Connecticut Rivers Council'),
    ( 69, 'Housatonic Council'),
    ( 72, 'Connecticut Yankee Council'),
    (216, 'Katahdin Area Council'),
    (218, 'Pine Tree Council'),
    (224, 'Cape Cod and Islands Council'),  
    (227, 'Spirit of Adventure Council'),    
    (230, 'Heart of New England Council'),
    (234, 'Western Massachusetts Council'),
    (251, 'Mayflower Council'),
    (330, 'Scouting America New Hampshire'),
    (546, 'Narragansett Council'),
    (592, 'Green Mountain Council');

/*******************************************************************************
  2. VOLUNTEER
     pref_name is always given: the column DEFAULT applies only when
     the column is omitted.
*******************************************************************************/
INSERT INTO volunteer (
    council_num, first_name, pref_name, last_name,
    email, phone, experience_baseline
) VALUES
    ( 66, 'Daniel',      'Dan',         'Albert',          'dalbert@snet.net',              '860-690-3954', 'EXPERIENCED'),
    (546, 'Bruce',       'Bruce',       'Alexander',       'alexandb@cox.net',              '401-578-4386', 'EXPERIENCED'),
    ( 69, 'James',       'James',       'Allan',           'jam19788@gmail.com',            '203-260-1351', 'EXPERIENCED'),
    ( 66, 'Nathaniel',   'Nathaniel',   'Austin-Mathley',  'ncam2017@gmail.com',            '860-235-3523', 'NEW'),
    ( 66, 'David',       'David',       'Bernard',         'davebernard06@gmail.com',       '860-335-4175', 'EXPERIENCED'),
    (546, 'John',        'John',        'Blanchard',       'foxblue@verizon.net',           '401-440-3523', 'EXPERIENCED'),
    (230, 'Thomas',      'Thomas',      'Chamberland',     'tchamberland301@gmail.com',     '508-735-5683', 'EXPERIENCED'),
    (251, 'Justin',      'Justin',      'Crisafulli',      'jm.crisafulli12@gmail.com',     '781-812-3631', 'EXPERIENCED'),
    (546, 'Jim',         'Jim',         'Cunha',           'cunhajim@gmail.com',            '401-368-1306', 'EXPERIENCED'),
    (218, 'Susan',       'Susan',       'Dexter',          'suedexter@ptcbsa.org',          '207-650-5318', 'EXPERIENCED'),
    (546, 'Stephen',     'Stephen',     'Dolan',           'sfdolan8@gmail.com',            '401-626-0208', 'EXPERIENCED'),
    (330, 'Craig',       'Craig',       'Donais',          'donais@nhscouter.com',          '603-289-2235', 'EXPERIENCED'),
    (230, 'Rodney',      'Rodney',      'Fagan',           'ramrodsci@gmail.com',           '978-337-1586', 'EXPERIENCED'),
    ( 72, 'Christopher', 'Christopher', 'Guarniere',       'chris.guarniere@gmail.com',     '203-641-3285', 'EXPERIENCED'),
    (234, 'Joshua',      'Joshua',      'Hall',            'stockbridge295@hotmail.com',    '413-464-4277', 'NEW'),
    ( 72, 'Neil',        'Neil',        'Harris',          'neilpatrickharris99@gmail.com', '860-575-2977', 'NEW'),
    (330, 'Timothy',     'Timothy',     'Hayes',           'tmhllc358@gmail.com',           '603-387-6743', 'EXPERIENCED'),
    (227, 'Lawrence',    'Larry',       'Healey',          'lahealey@comcast.net',          '978-815-1460', 'EXPERIENCED'),
    ( 66, 'Robin',       'Robin',       'Heath',           'smrheath@comcast.net',          '860-874-3035', 'EXPERIENCED'),
    (224, 'Kenneth',     'Kenneth',     'Hildebrand',      'masshwy@gmail.com',             '508-648-7163', 'EXPERIENCED'),
    (592, 'Jon',         'Jon',         'Hosford',         'jhosford@gmail.com',            '802-279-4469', 'EXPERIENCED'),
    (546, 'Bob',         'Bob',         'Howard',          'r.howard@campnorse.org',        '508-982-3326', 'EXPERIENCED'),
    (234, 'Cheryl',      'Cheryl',      'Izyk',            'cdizyk@comcast.net',            '413-552-9148', 'EXPERIENCED'),
    (234, 'Peter',       'Peter',       'Izyk',            'peterbearne51@comcast.net',     '413-283-5771', 'EXPERIENCED'),
    ( 66, 'R David',     'David',       'Lee',             'rdavelee@outlook.com',          '860-481-0314', 'EXPERIENCED'),
    ( 66, 'Thomas',      'Tom',         'Leisten',         'tleisten@campworkcoeman.org',   '860-480-8076', 'EXPERIENCED'),
    (546, 'Michael',     'Michael',     'McCormack',       'mikemccormack@comcast.net',     '508-965-1075', 'EXPERIENCED'),
    ( 72, 'Mike',        'Mike',        'Migliore',        'mmigliorexc@gmail.com',         '732-259-4207', 'EXPERIENCED'),
    (218, 'Michael',     'Michael',     'Mirisola',        'mmirisola@roadrunner.com',      '207-651-4074', 'EXPERIENCED'),
    ( 66, 'James',       'James',       'Moore',           'seamuso@cox.net',               '860-490-8352', 'EXPERIENCED'),
    ( 66, 'Zach',        'Zach',        'Nailon',          'zachnailon.jnw@gmail.com',      '860-333-4125', 'EXPERIENCED'),
    (230, 'Paul',        'Paul',        'Neslusan',        'paul_neslusan@msn.com',         '508-353-7562', 'EXPERIENCED'),
    (251, 'Cyndi',       'Cyndi',       'Norton',          'cyndinorton76@gmail.com',       '339-235-0048', 'EXPERIENCED'),
    (251, 'Paul',        'Paul',        'Norton',          'pfnorton76@gmail.com',          '339-235-0047', 'NEW'),
    (251, 'Scott',       'Scott',       'O''Brien',        'scotteobrien@gmail.com',        '508-740-7541', 'EXPERIENCED'),
    (234, 'Dave',        'Dave',        'O''Leary',        'oleary@scouting-oec.org',       '413-409-2301', 'EXPERIENCED'),
    ( 66, 'Susan',       'Susan',       'Phillips',        'sjphillips13@gmail.com',        '860-458-9000', 'NEW'),
    (230, 'Mike',        'Mike',        'Prifti',          'mikeprifti@gmail.com',          '508-769-1023', 'EXPERIENCED'),
    ( 66, 'David',       'David',       'Rohlfing',        'darohlfing@gmail.com',          '203-707-0015', 'EXPERIENCED'),
    (546, 'Steven',      'Steven',      'Rottenberg',      'rfam1988@verizon.net',          '401-524-2004', 'EXPERIENCED'),
    ( 66, 'Michael',     'Michael',     'Rutty',           'mwr90@aol.com',                 '860-558-8888', 'NEW'),
    (234, 'Stephen',     'Stephen',     'Scannell',        'spscannelldds@yahoo.com',       '413-896-9061', 'EXPERIENCED'),
    (546, 'Paul',        'Paul',        'Schofield',       'paul.schofield.bsa@gmail.com',  '401-742-4744', 'EXPERIENCED'),
    (546, 'Michael',     'Michael',     'Schwab',          'michaelschwab126@gmail.com',    '401-226-4220', 'EXPERIENCED'),
    (592, 'Barry',       'Barry',       'Simays',          'barry.simays@gmail.com',        '802-363-3655', 'EXPERIENCED'),
    (592, 'Richard',     'Richard',     'Simays',          'rsimays@myfairpoint.net',       '802-635-7080', 'EXPERIENCED'),
    (330, 'Elwin',       'Elwin',       'Spray',           'elwinspray@gmail.com',          '937-426-1086', 'EXPERIENCED'),
    (218, 'Gregory',     'Gregory',     'Valcourt',        'gregory.valcourt@gmail.com',    '603-312-6032', 'EXPERIENCED'),
    (218, 'Scott',       'Scott',       'Valcourt',        'scott@valcourt.org',            '603-380-2860', 'EXPERIENCED'),
    ( 66, 'Nicholas',    'Nicholas',    'Waleszczyk',      'nicholas.waleszczyk@gmail.com', '860-634-2286', 'EXPERIENCED'),
    ( 69, 'James',       'James',       'Walsh Jr',        'jimwalsh1224@yahoo.com',        '203-231-0992', 'EXPERIENCED'),
    (234, 'Jim',         'Jim',         'Waters',          'jcwaters25@gmail.com',          '401-588-4775', 'EXPERIENCED'),
    ( 72, 'Chester',     'Chester',     'Wickett',         'cwickett@optonline.net',        '203-921-9706', 'EXPERIENCED'),
    (234, 'John',        'John',        'Willemain',       'johnwillemain@comcast.net',     '413-283-4363', 'NEW');

/*******************************************************************************
  3. ON 2026 TEAMS BUT NOT ON THE ZONE 11 LIST: home council unknown.
     The council in brackets is only a guess from the email domain or
     phone.
*******************************************************************************/
-- INSERT INTO volunteer (
--     council_num, first_name, pref_name, last_name,
--     email, phone, experience_baseline
-- ) VALUES
--     (___, 'Amanda', 'Amanda', 'Rydlewski', 'amanda.rydlewski@dwccamping.org', '603-581-5461', 'NEW'),          -- [330?]
--     (___, 'Ken',    'Ken',    'DeMars',    'demarskr@aol.com',                '508-517-2348', 'EXPERIENCED'),  -- [unknown]
--     (___, 'Eric',   'Eric',   'Hobson',    'erichobson@ptcbsa.org',           '207-298-0576', 'NEW'),          -- [218?]
--     (___, 'Richard','Richard','Mason',     'mason@nhscouter.com',             '603-396-8604', 'EXPERIENCED'),  -- [330?]
--     (___, 'Ryan',   'Ryan',   'Piazza',    'ryan@mayflowerbsa.org',           '978-518-0140', 'NEW');          -- [251?]

COMMIT;

/*******************************************************************************
  4. VERIFICATION
     Expected: council 13; volunteer 54 (47 EXPERIENCED, 7 NEW)
*******************************************************************************/
SELECT 'council' AS table_name, COUNT(*) AS row_count
FROM council WHERE council_num > 0
UNION ALL
SELECT 'volunteer', COUNT(*) FROM volunteer WHERE volunteer_id > 0;

SELECT experience_baseline, COUNT(*) AS volunteers
FROM volunteer
WHERE volunteer_id > 0
GROUP BY experience_baseline;
