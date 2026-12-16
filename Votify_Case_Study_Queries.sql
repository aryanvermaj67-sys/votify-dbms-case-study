-- VOTIFY - DBMS CASE STUDY QUERIES | Aryan Verma | 2510992898

-- CASE 1 (Phase 1 - Case Study): no SQL queries

-- CASE 2 (Phase 2 - ER Model and Relational Mapping): no SQL queries

-- CASE 3 (Phase 3 - Normalization and Table Implementation)

-- CASE 3 | 3.1 Create the database and the 20 BCNF tables (DDL)
USE votify;

-- CASE 3 | Table 1: administrator
CREATE TABLE administrator (
  admin_id        INT          NOT NULL AUTO_INCREMENT,
  first_name      VARCHAR(40)  NOT NULL,
  middle_name     VARCHAR(40)  NULL,
  last_name       VARCHAR(40)  NOT NULL,
  designation     VARCHAR(60)  NOT NULL,
  official_email  VARCHAR(100) NOT NULL,
  security_token  VARCHAR(128) NOT NULL,
  appointed_on    DATE         NOT NULL,
  admin_status    VARCHAR(10)  NOT NULL DEFAULT 'Active',
  last_login_at   TIMESTAMP    NULL,
  CONSTRAINT pk_administrator PRIMARY KEY (admin_id),
  CONSTRAINT uq_admin_email   UNIQUE (official_email),
  CONSTRAINT uq_admin_token   UNIQUE (security_token),
  CONSTRAINT chk_admin_status CHECK (admin_status IN ('Active','Suspended'))
);

-- CASE 3 | Table 2: admin_contact (multivalued attribute)
CREATE TABLE admin_contact (
  admin_id        INT         NOT NULL,
  contact_number  VARCHAR(15) NOT NULL,
  CONSTRAINT pk_admin_contact PRIMARY KEY (admin_id, contact_number),
  CONSTRAINT fk_admin_contact_admin FOREIGN KEY (admin_id)
    REFERENCES administrator(admin_id) ON DELETE CASCADE ON UPDATE CASCADE
);

-- CASE 3 | Table 3: voter
CREATE TABLE voter (
  voter_id             INT          NOT NULL AUTO_INCREMENT,
  first_name           VARCHAR(40)  NOT NULL,
  middle_name          VARCHAR(40)  NULL,
  last_name            VARCHAR(40)  NOT NULL,
  date_of_birth        DATE         NOT NULL,
  gender               CHAR(1)      NOT NULL,
  email                VARCHAR(100) NOT NULL,
  house_no             VARCHAR(20)  NULL,
  street               VARCHAR(80)  NULL,
  city                 VARCHAR(50)  NOT NULL,
  state                VARCHAR(50)  NOT NULL,
  pin_code             CHAR(6)      NOT NULL,
  member_reference_no  VARCHAR(30)  NOT NULL,
  registered_on        DATE         NOT NULL DEFAULT (CURRENT_DATE),
  kyc_status           VARCHAR(10)  NOT NULL DEFAULT 'Pending',
  kyc_remarks          VARCHAR(255) NULL,
  account_status       VARCHAR(10)  NOT NULL DEFAULT 'Active',
  verified_by_admin_id INT          NULL,
  verified_on          TIMESTAMP    NULL,
  CONSTRAINT pk_voter PRIMARY KEY (voter_id),
  CONSTRAINT uq_voter_email UNIQUE (email),
  CONSTRAINT uq_voter_member_ref UNIQUE (member_reference_no),
  CONSTRAINT fk_voter_verified_by FOREIGN KEY (verified_by_admin_id)
    REFERENCES administrator(admin_id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT chk_voter_gender  CHECK (gender IN ('M','F','O')),
  CONSTRAINT chk_voter_kyc     CHECK (kyc_status IN ('Pending','Verified','Rejected')),
  CONSTRAINT chk_voter_account CHECK (account_status IN ('Active','Blocked')),
  CONSTRAINT chk_voter_verifier CHECK ((kyc_status = 'Pending' AND verified_by_admin_id IS NULL)
                                    OR (kyc_status <> 'Pending' AND verified_by_admin_id IS NOT NULL)),
  CONSTRAINT chk_voter_remarks CHECK (kyc_status <> 'Rejected' OR kyc_remarks IS NOT NULL)
);

-- CASE 3 | Table 4: voter_contact (multivalued attribute)
CREATE TABLE voter_contact (
  voter_id        INT         NOT NULL,
  contact_number  VARCHAR(15) NOT NULL,
  CONSTRAINT pk_voter_contact PRIMARY KEY (voter_id, contact_number),
  CONSTRAINT fk_voter_contact_voter FOREIGN KEY (voter_id)
    REFERENCES voter(voter_id) ON DELETE CASCADE ON UPDATE CASCADE
);

-- CASE 3 | Table 5: identity_document (weak entity, owner VOTER)
CREATE TABLE identity_document (
  voter_id              INT          NOT NULL,
  document_seq_no       SMALLINT     NOT NULL,
  document_type         VARCHAR(20)  NOT NULL,
  document_reference_no VARCHAR(40)  NOT NULL,
  issued_by             VARCHAR(80)  NULL,
  submitted_on          TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  verification_state    VARCHAR(10)  NOT NULL DEFAULT 'Submitted',
  verified_by_admin_id  INT          NULL,
  verified_on           TIMESTAMP    NULL,
  rejection_remarks     VARCHAR(255) NULL,
  CONSTRAINT pk_identity_document PRIMARY KEY (voter_id, document_seq_no),
  CONSTRAINT uq_document_ref UNIQUE (document_type, document_reference_no),
  CONSTRAINT fk_document_voter FOREIGN KEY (voter_id)
    REFERENCES voter(voter_id) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_document_verified_by FOREIGN KEY (verified_by_admin_id)
    REFERENCES administrator(admin_id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT chk_document_seq   CHECK (document_seq_no >= 1),
  CONSTRAINT chk_document_type  CHECK (document_type IN ('Government ID','Membership Card',
                                                        'Employment Proof','Residence Proof')),
  CONSTRAINT chk_document_state CHECK (verification_state IN ('Submitted','Accepted','Rejected')),
  CONSTRAINT chk_document_reject CHECK (verification_state <> 'Rejected' OR rejection_remarks IS NOT NULL),
  CONSTRAINT chk_document_verifier CHECK (verification_state = 'Submitted' OR verified_by_admin_id IS NOT NULL)
);

-- CASE 3 | Table 6: candidate
CREATE TABLE candidate (
  candidate_id            INT          NOT NULL AUTO_INCREMENT,
  first_name              VARCHAR(40)  NOT NULL,
  middle_name             VARCHAR(40)  NULL,
  last_name               VARCHAR(40)  NOT NULL,
  date_of_birth           DATE         NOT NULL,
  email                   VARCHAR(100) NOT NULL,
  department_or_unit      VARCHAR(80)  NULL,
  years_of_membership     SMALLINT     NOT NULL DEFAULT 0,
  profile_photo_reference VARCHAR(255) NULL,
  registered_on           DATE         NOT NULL DEFAULT (CURRENT_DATE),
  candidate_status        VARCHAR(10)  NOT NULL DEFAULT 'Active',
  CONSTRAINT pk_candidate PRIMARY KEY (candidate_id),
  CONSTRAINT uq_candidate_email UNIQUE (email),
  CONSTRAINT chk_candidate_years  CHECK (years_of_membership >= 0),
  CONSTRAINT chk_candidate_status CHECK (candidate_status IN ('Active','Debarred'))
);

-- CASE 3 | Table 7: candidate_contact (multivalued attribute)
CREATE TABLE candidate_contact (
  candidate_id    INT         NOT NULL,
  contact_number  VARCHAR(15) NOT NULL,
  CONSTRAINT pk_candidate_contact PRIMARY KEY (candidate_id, contact_number),
  CONSTRAINT fk_candidate_contact_candidate FOREIGN KEY (candidate_id)
    REFERENCES candidate(candidate_id) ON DELETE CASCADE ON UPDATE CASCADE
);

-- CASE 3 | Table 8: candidate_qualification (multivalued attribute)
CREATE TABLE candidate_qualification (
  candidate_id   INT          NOT NULL,
  qualification  VARCHAR(100) NOT NULL,
  CONSTRAINT pk_candidate_qualification PRIMARY KEY (candidate_id, qualification),
  CONSTRAINT fk_candidate_qualification_candidate FOREIGN KEY (candidate_id)
    REFERENCES candidate(candidate_id) ON DELETE CASCADE ON UPDATE CASCADE
);

-- CASE 3 | Table 9: election (election_year removed for BCNF; FD13 kept by a functional unique index)
CREATE TABLE election (
  election_id               INT          NOT NULL AUTO_INCREMENT,
  election_title            VARCHAR(150) NOT NULL,
  organisation_name         VARCHAR(150) NOT NULL,
  election_type             VARCHAR(40)  NOT NULL,
  notification_date         DATE         NOT NULL,
  nomination_start_date     DATE         NOT NULL,
  nomination_end_date       DATE         NOT NULL,
  scrutiny_date             DATE         NOT NULL,
  poll_start_datetime       TIMESTAMP    NOT NULL,
  poll_end_datetime         TIMESTAMP    NOT NULL,
  counting_date             DATE         NOT NULL,
  minimum_voting_age        SMALLINT     NOT NULL DEFAULT 18,
  election_state            VARCHAR(15)  NOT NULL DEFAULT 'Announced',
  declared_by_admin_id      INT          NOT NULL,
  declared_on               DATE         NOT NULL,
  notification_reference_no VARCHAR(40)  NOT NULL,
  CONSTRAINT pk_election PRIMARY KEY (election_id),
  CONSTRAINT uq_election_notif_ref UNIQUE (notification_reference_no),
  UNIQUE KEY uq_election_title_year (organisation_name, election_title, (YEAR(notification_date))),
  CONSTRAINT fk_election_declared_by FOREIGN KEY (declared_by_admin_id)
    REFERENCES administrator(admin_id) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT chk_election_age   CHECK (minimum_voting_age >= 1),
  CONSTRAINT chk_election_state CHECK (election_state IN ('Announced','Nomination Open','Scrutiny',
                                                        'Voting','Closed','Declared')),
  CONSTRAINT chk_election_dates CHECK (notification_date <= nomination_start_date
                                   AND nomination_start_date < nomination_end_date
                                   AND nomination_end_date <= scrutiny_date
                                   AND scrutiny_date < CAST(poll_start_datetime AS DATE)
                                   AND poll_start_datetime < poll_end_datetime
                                   AND CAST(poll_end_datetime AS DATE) <= counting_date)
);

-- CASE 3 | Table 10: post (weak entity, owner ELECTION)
CREATE TABLE post (
  election_id           INT          NOT NULL,
  post_code             VARCHAR(10)  NOT NULL,
  post_title            VARCHAR(100) NOT NULL,
  post_description      VARCHAR(500) NULL,
  seats_available       SMALLINT     NOT NULL DEFAULT 1,
  eligibility_criteria  VARCHAR(500) NULL,
  nomination_deadline   TIMESTAMP    NOT NULL,
  voting_start_datetime TIMESTAMP    NOT NULL,
  voting_end_datetime   TIMESTAMP    NOT NULL,
  post_state            VARCHAR(20)  NOT NULL DEFAULT 'Draft',
  CONSTRAINT pk_post PRIMARY KEY (election_id, post_code),
  CONSTRAINT uq_post_title UNIQUE (election_id, post_title),
  CONSTRAINT fk_post_election FOREIGN KEY (election_id)
    REFERENCES election(election_id) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT chk_post_seats  CHECK (seats_available > 0),
  CONSTRAINT chk_post_window CHECK (nomination_deadline < voting_start_datetime
                                AND voting_start_datetime < voting_end_datetime),
  CONSTRAINT chk_post_state  CHECK (post_state IN ('Draft','Open','Voting','Closed','Result Declared'))
);

-- CASE 3 | Table 11: electoral_roll_entry (associative entity VOTER x POST)
CREATE TABLE electoral_roll_entry (
  enrolment_id         INT          NOT NULL AUTO_INCREMENT,
  voter_id             INT          NOT NULL,
  election_id          INT          NOT NULL,
  post_code            VARCHAR(10)  NOT NULL,
  enrolled_on          TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  enrolled_by_admin_id INT          NOT NULL,
  eligibility_basis    VARCHAR(200) NOT NULL,
  roll_serial_no       INT          NOT NULL,
  has_voted_flag       CHAR(1)      NOT NULL DEFAULT 'N',
  ballot_issued_on     TIMESTAMP    NULL,
  CONSTRAINT pk_electoral_roll_entry PRIMARY KEY (enrolment_id),
  CONSTRAINT uq_roll_voter_post UNIQUE (voter_id, election_id, post_code),
  CONSTRAINT uq_roll_serial UNIQUE (election_id, post_code, roll_serial_no),
  CONSTRAINT fk_roll_voter FOREIGN KEY (voter_id)
    REFERENCES voter(voter_id) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_roll_post FOREIGN KEY (election_id, post_code)
    REFERENCES post(election_id, post_code) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_roll_enrolled_by FOREIGN KEY (enrolled_by_admin_id)
    REFERENCES administrator(admin_id) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT chk_roll_serial CHECK (roll_serial_no > 0),
  CONSTRAINT chk_roll_flag   CHECK (has_voted_flag IN ('Y','N')),
  CONSTRAINT chk_roll_issued CHECK (has_voted_flag = 'N' OR ballot_issued_on IS NOT NULL)
);

-- CASE 3 | Table 12: nomination (associative entity CANDIDATE x POST)
CREATE TABLE nomination (
  nomination_id           INT          NOT NULL AUTO_INCREMENT,
  candidate_id            INT          NOT NULL,
  election_id             INT          NOT NULL,
  post_code               VARCHAR(10)  NOT NULL,
  filed_on                TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  proposer_member_no      VARCHAR(30)  NOT NULL,
  seconder_member_no      VARCHAR(30)  NOT NULL,
  nomination_status       VARCHAR(10)  NOT NULL DEFAULT 'Filed',
  scrutinised_by_admin_id INT          NULL,
  scrutinised_on          TIMESTAMP    NULL,
  rejection_grounds       VARCHAR(500) NULL,
  withdrawn_on            TIMESTAMP    NULL,
  ballot_serial_no        INT          NULL,
  CONSTRAINT pk_nomination PRIMARY KEY (nomination_id),
  CONSTRAINT uq_nomination_cand_post UNIQUE (candidate_id, election_id, post_code),
  CONSTRAINT uq_nomination_serial    UNIQUE (election_id, post_code, ballot_serial_no),
  CONSTRAINT uq_nomination_post_ref  UNIQUE (nomination_id, election_id, post_code),
  CONSTRAINT fk_nomination_candidate FOREIGN KEY (candidate_id)
    REFERENCES candidate(candidate_id) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_nomination_post FOREIGN KEY (election_id, post_code)
    REFERENCES post(election_id, post_code) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_nomination_scrutinised_by FOREIGN KEY (scrutinised_by_admin_id)
    REFERENCES administrator(admin_id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT chk_nomination_status  CHECK (nomination_status IN ('Filed','Approved','Rejected','Withdrawn')),
  CONSTRAINT chk_nomination_members CHECK (proposer_member_no <> seconder_member_no),
  CONSTRAINT chk_nomination_rejected CHECK (nomination_status <> 'Rejected'
            OR (rejection_grounds IS NOT NULL AND scrutinised_by_admin_id IS NOT NULL)),
  CONSTRAINT chk_nomination_approved CHECK (nomination_status <> 'Approved'
            OR (scrutinised_by_admin_id IS NOT NULL AND ballot_serial_no IS NOT NULL)),
  CONSTRAINT chk_nomination_serial    CHECK (nomination_status = 'Approved' OR ballot_serial_no IS NULL),
  CONSTRAINT chk_nomination_withdrawn CHECK (nomination_status <> 'Withdrawn' OR withdrawn_on IS NOT NULL)
);

-- CASE 3 | Table 13: symbol
CREATE TABLE symbol (
  symbol_id              INT          NOT NULL AUTO_INCREMENT,
  symbol_name            VARCHAR(60)  NOT NULL,
  symbol_image_reference VARCHAR(255) NOT NULL,
  symbol_category        VARCHAR(40)  NULL,
  added_on               DATE         NOT NULL DEFAULT (CURRENT_DATE),
  symbol_state           VARCHAR(10)  NOT NULL DEFAULT 'Available',
  CONSTRAINT pk_symbol PRIMARY KEY (symbol_id),
  CONSTRAINT uq_symbol_name UNIQUE (symbol_name),
  CONSTRAINT chk_symbol_state CHECK (symbol_state IN ('Available','Allotted','Retired'))
);

-- CASE 3 | Table 14: campaign
CREATE TABLE campaign (
  campaign_id              INT          NOT NULL AUTO_INCREMENT,
  nomination_id            INT          NOT NULL,
  election_id              INT          NOT NULL,
  post_code                VARCHAR(10)  NOT NULL,
  symbol_id                INT          NOT NULL,
  allotted_on              TIMESTAMP    NOT NULL,
  allotted_by_admin_id     INT          NOT NULL,
  campaign_slogan          VARCHAR(200) NULL,
  manifesto_text           TEXT         NULL,
  campaign_photo_reference VARCHAR(255) NULL,
  published_on             TIMESTAMP    NULL,
  last_updated_on          TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  campaign_state           VARCHAR(10)  NOT NULL DEFAULT 'Draft',
  CONSTRAINT pk_campaign PRIMARY KEY (campaign_id),
  CONSTRAINT uq_campaign_nomination  UNIQUE (nomination_id),
  CONSTRAINT uq_campaign_post_symbol UNIQUE (election_id, post_code, symbol_id),
  CONSTRAINT fk_campaign_nomination FOREIGN KEY (nomination_id, election_id, post_code)
    REFERENCES nomination(nomination_id, election_id, post_code) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_campaign_symbol FOREIGN KEY (symbol_id)
    REFERENCES symbol(symbol_id) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_campaign_allotted_by FOREIGN KEY (allotted_by_admin_id)
    REFERENCES administrator(admin_id) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT chk_campaign_state CHECK (campaign_state IN ('Draft','Published')),
  CONSTRAINT chk_campaign_published CHECK (campaign_state = 'Draft'
            OR (manifesto_text IS NOT NULL AND published_on IS NOT NULL))
);

-- CASE 3 | Table 15: campaign_agenda_point (multivalued attribute)
CREATE TABLE campaign_agenda_point (
  campaign_id  INT          NOT NULL,
  point_no     SMALLINT     NOT NULL,
  agenda_point VARCHAR(300) NOT NULL,
  CONSTRAINT pk_campaign_agenda_point PRIMARY KEY (campaign_id, point_no),
  CONSTRAINT fk_agenda_campaign FOREIGN KEY (campaign_id)
    REFERENCES campaign(campaign_id) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT chk_agenda_point_no CHECK (point_no >= 1)
);

-- CASE 3 | Table 16: ballot (is_valid and the post copy removed for 3NF)
CREATE TABLE ballot (
  ballot_id         BIGINT      NOT NULL AUTO_INCREMENT,
  enrolment_id      INT         NOT NULL,
  nomination_id     INT         NOT NULL,
  cast_at_timestamp TIMESTAMP   NOT NULL DEFAULT CURRENT_TIMESTAMP,
  ballot_state      VARCHAR(12) NOT NULL DEFAULT 'Accepted',
  verification_hash CHAR(64)    NOT NULL,
  counted_flag      CHAR(1)     NOT NULL DEFAULT 'N',
  CONSTRAINT pk_ballot PRIMARY KEY (ballot_id),
  CONSTRAINT uq_ballot_enrolment UNIQUE (enrolment_id),
  CONSTRAINT fk_ballot_enrolment FOREIGN KEY (enrolment_id)
    REFERENCES electoral_roll_entry(enrolment_id) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_ballot_nomination FOREIGN KEY (nomination_id)
    REFERENCES nomination(nomination_id) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT chk_ballot_state   CHECK (ballot_state IN ('Accepted','Invalidated')),
  CONSTRAINT chk_ballot_counted CHECK (counted_flag IN ('Y','N'))
);

-- CASE 3 | Table 17: vote_receipt (weak entity, owner BALLOT; receipt_state removed for 2NF)
CREATE TABLE vote_receipt (
  ballot_id         BIGINT      NOT NULL,
  receipt_seq_no    SMALLINT    NOT NULL,
  receipt_code      VARCHAR(40) NOT NULL,
  issued_at         TIMESTAMP   NOT NULL,
  verification_code VARCHAR(64) NOT NULL,
  delivery_channel  VARCHAR(20) NOT NULL,
  CONSTRAINT pk_vote_receipt PRIMARY KEY (ballot_id, receipt_seq_no),
  CONSTRAINT uq_receipt_code UNIQUE (receipt_code),
  CONSTRAINT fk_receipt_ballot FOREIGN KEY (ballot_id)
    REFERENCES ballot(ballot_id) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT chk_receipt_seq     CHECK (receipt_seq_no >= 1),
  CONSTRAINT chk_receipt_channel CHECK (delivery_channel IN ('Screen','Email','SMS'))
);

-- CASE 3 | Table 18: result
CREATE TABLE result (
  result_id            INT         NOT NULL AUTO_INCREMENT,
  election_id          INT         NOT NULL,
  post_code            VARCHAR(10) NOT NULL,
  nomination_id        INT         NOT NULL,
  votes_secured        INT         NOT NULL,
  rank_position        SMALLINT    NOT NULL,
  is_winner            CHAR(1)     NOT NULL DEFAULT 'N',
  declared_by_admin_id INT         NOT NULL,
  declared_at          TIMESTAMP   NOT NULL,
  result_state         VARCHAR(12) NOT NULL DEFAULT 'Provisional',
  CONSTRAINT pk_result PRIMARY KEY (result_id),
  CONSTRAINT uq_result_nomination UNIQUE (nomination_id),
  CONSTRAINT fk_result_post FOREIGN KEY (election_id, post_code)
    REFERENCES post(election_id, post_code) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_result_nomination FOREIGN KEY (nomination_id, election_id, post_code)
    REFERENCES nomination(nomination_id, election_id, post_code) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_result_declared_by FOREIGN KEY (declared_by_admin_id)
    REFERENCES administrator(admin_id) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT chk_result_votes  CHECK (votes_secured >= 0),
  CONSTRAINT chk_result_rank   CHECK (rank_position >= 1),
  CONSTRAINT chk_result_winner CHECK (is_winner IN ('Y','N')),
  CONSTRAINT chk_result_state  CHECK (result_state IN ('Provisional','Final'))
);

-- CASE 3 | Table 19: announcement
CREATE TABLE announcement (
  announcement_id    INT          NOT NULL AUTO_INCREMENT,
  election_id        INT          NOT NULL,
  posted_by_admin_id INT          NOT NULL,
  announcement_title VARCHAR(150) NOT NULL,
  announcement_body  TEXT         NOT NULL,
  priority_level     VARCHAR(6)   NOT NULL,
  audience_role      VARCHAR(15)  NOT NULL DEFAULT 'All',
  posted_on          TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  valid_till         TIMESTAMP    NULL,
  announcement_state VARCHAR(10)  NOT NULL DEFAULT 'Published',
  CONSTRAINT pk_announcement PRIMARY KEY (announcement_id),
  CONSTRAINT fk_announcement_election FOREIGN KEY (election_id)
    REFERENCES election(election_id) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_announcement_posted_by FOREIGN KEY (posted_by_admin_id)
    REFERENCES administrator(admin_id) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT chk_announcement_priority CHECK (priority_level IN ('High','Medium','Low')),
  CONSTRAINT chk_announcement_audience CHECK (audience_role IN ('All','Voter','Candidate','Administrator')),
  CONSTRAINT chk_announcement_valid    CHECK (valid_till IS NULL OR valid_till > posted_on),
  CONSTRAINT chk_announcement_state    CHECK (announcement_state IN ('Published','Archived'))
);

-- CASE 3 | Table 20: activity_log
CREATE TABLE activity_log (
  log_id               BIGINT        NOT NULL AUTO_INCREMENT,
  actor_role           VARCHAR(15)   NOT NULL,
  actor_id             INT           NULL,
  action_type          VARCHAR(50)   NOT NULL,
  action_details       VARCHAR(1000) NULL,
  affected_entity_name VARCHAR(40)   NULL,
  affected_record_id   VARCHAR(60)   NULL,
  action_outcome       VARCHAR(7)    NOT NULL,
  logged_at            TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  origin_address       VARCHAR(45)   NOT NULL,
  CONSTRAINT pk_activity_log PRIMARY KEY (log_id),
  CONSTRAINT chk_log_role    CHECK (actor_role IN ('Administrator','Candidate','Voter','System')),
  CONSTRAINT chk_log_actor   CHECK ((actor_role = 'System') = (actor_id IS NULL)),
  CONSTRAINT chk_log_outcome CHECK (action_outcome IN ('Success','Failure'))
);

-- CASE 3 | 3.2 Triggers for rule 19 (ballot's roll entry and nomination must be for the same post)
DELIMITER //
CREATE TRIGGER trg_ballot_same_post_ins BEFORE INSERT ON ballot
FOR EACH ROW
BEGIN
  IF NOT EXISTS (SELECT 1
                   FROM electoral_roll_entry e
                   JOIN nomination n
                     ON n.election_id = e.election_id AND n.post_code = e.post_code
                  WHERE e.enrolment_id = NEW.enrolment_id
                    AND n.nomination_id = NEW.nomination_id) THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Rule 19: roll entry and nomination are for different posts';
  END IF;
END//

CREATE TRIGGER trg_ballot_same_post_upd BEFORE UPDATE ON ballot
FOR EACH ROW
BEGIN
  IF NOT EXISTS (SELECT 1
                   FROM electoral_roll_entry e
                   JOIN nomination n
                     ON n.election_id = e.election_id AND n.post_code = e.post_code
                  WHERE e.enrolment_id = NEW.enrolment_id
                    AND n.nomination_id = NEW.nomination_id) THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Rule 19: roll entry and nomination are for different posts';
  END IF;
END//
DELIMITER ;

-- CASE 3 | 3.3 Views that rebuild the derived attributes removed by normalization
CREATE VIEW v_election AS
SELECT el.*, YEAR(el.notification_date) AS election_year
  FROM election el;

CREATE VIEW v_ballot AS
SELECT b.ballot_id, b.enrolment_id, b.nomination_id,
       e.election_id, e.post_code,
       b.cast_at_timestamp, b.ballot_state, b.verification_hash, b.counted_flag,
       CASE WHEN b.ballot_state = 'Accepted' THEN 'Y' ELSE 'N' END AS is_valid
  FROM ballot b
  JOIN electoral_roll_entry e ON e.enrolment_id = b.enrolment_id;

CREATE VIEW v_vote_receipt AS
SELECT r.*,
       CASE WHEN r.receipt_seq_no = 1 THEN 'Issued' ELSE 'Reissued' END AS receipt_state
  FROM vote_receipt r;

-- CASE 3 | 3.4 Verification queries (V1 - V11)
-- CASE 3 | V1 Server version, 20 base tables + 3 views
SELECT VERSION();
SHOW FULL TABLES;

-- CASE 3 | V2 Row count of every table
SELECT 'administrator' AS table_name, COUNT(*) AS row_count FROM administrator
UNION ALL SELECT 'admin_contact',           COUNT(*) FROM admin_contact
UNION ALL SELECT 'voter',                   COUNT(*) FROM voter
UNION ALL SELECT 'voter_contact',           COUNT(*) FROM voter_contact
UNION ALL SELECT 'identity_document',       COUNT(*) FROM identity_document
UNION ALL SELECT 'candidate',               COUNT(*) FROM candidate
UNION ALL SELECT 'candidate_contact',       COUNT(*) FROM candidate_contact
UNION ALL SELECT 'candidate_qualification', COUNT(*) FROM candidate_qualification
UNION ALL SELECT 'election',                COUNT(*) FROM election
UNION ALL SELECT 'post',                    COUNT(*) FROM post
UNION ALL SELECT 'electoral_roll_entry',    COUNT(*) FROM electoral_roll_entry
UNION ALL SELECT 'nomination',              COUNT(*) FROM nomination
UNION ALL SELECT 'symbol',                  COUNT(*) FROM symbol
UNION ALL SELECT 'campaign',                COUNT(*) FROM campaign
UNION ALL SELECT 'campaign_agenda_point',   COUNT(*) FROM campaign_agenda_point
UNION ALL SELECT 'ballot',                  COUNT(*) FROM ballot
UNION ALL SELECT 'vote_receipt',            COUNT(*) FROM vote_receipt
UNION ALL SELECT 'result',                  COUNT(*) FROM result
UNION ALL SELECT 'announcement',            COUNT(*) FROM announcement
UNION ALL SELECT 'activity_log',            COUNT(*) FROM activity_log;

-- CASE 3 | V3 Structure of the two tables changed by normalization
DESCRIBE ballot;
DESCRIBE vote_receipt;

-- CASE 3 | V4 PK / FK / UNIQUE / CHECK constraints per table
SELECT table_name,
       SUM(constraint_type = 'PRIMARY KEY') AS pk,
       SUM(constraint_type = 'FOREIGN KEY') AS fk,
       SUM(constraint_type = 'UNIQUE')      AS uq,
       SUM(constraint_type = 'CHECK')       AS chk
  FROM information_schema.table_constraints
 WHERE table_schema = 'votify'
 GROUP BY table_name
 ORDER BY table_name;

-- CASE 3 | V5 All foreign keys with their ON DELETE / ON UPDATE rules
SELECT table_name, constraint_name, referenced_table_name AS refers_to,
       delete_rule, update_rule
  FROM information_schema.referential_constraints
 WHERE constraint_schema = 'votify'
 ORDER BY table_name, constraint_name;

-- CASE 3 | V6 Functional unique index (FD13) and the triggers
SELECT index_name, seq_in_index, column_name, expression, non_unique
  FROM information_schema.statistics
 WHERE table_schema = 'votify' AND table_name = 'election' AND index_name = 'uq_election_title_year';
SELECT trigger_name, action_timing, event_manipulation, event_object_table
  FROM information_schema.triggers
 WHERE trigger_schema = 'votify';

-- CASE 3 | V7-V11 Sample records of the tables
SELECT admin_id, first_name, last_name, designation, official_email, admin_status FROM administrator;
SELECT * FROM voter;
SELECT * FROM identity_document;
SELECT * FROM election;
SELECT election_id, post_code, post_title, seats_available, post_state FROM post;
SELECT * FROM electoral_roll_entry;
SELECT * FROM nomination;
SELECT * FROM campaign;
SELECT * FROM symbol;
SELECT * FROM ballot;
SELECT * FROM vote_receipt;
SELECT * FROM result;
SELECT * FROM admin_contact;
SELECT * FROM candidate_qualification;
SELECT * FROM campaign_agenda_point;
SELECT * FROM announcement;
SELECT * FROM activity_log;

-- CASE 3 | 3.5 Constraint tests (C1 - C6) -- Expected: ERROR on most of them
-- CASE 3 | C1 PRIMARY KEY - duplicate admin_id / duplicate (voter_id, contact_number) Expected: ERROR 1062
INSERT INTO administrator (admin_id, first_name, last_name, designation, official_email, security_token, appointed_on)
VALUES (1, 'Test', 'User', 'Observer', 'test.user@votify.org', 'tok-test', '2026-11-12');
INSERT INTO voter_contact (voter_id, contact_number) VALUES (1, '9812300001');

-- CASE 3 | C2 FOREIGN KEY - no parent row / RESTRICT on delete Expected: ERROR 1452, 1452, 1451
INSERT INTO voter_contact (voter_id, contact_number) VALUES (99, '9000000000');
INSERT INTO electoral_roll_entry (voter_id, election_id, post_code, enrolled_by_admin_id, eligibility_basis, roll_serial_no)
VALUES (5, 1, 'TREAS', 1, 'Verified member', 9);
DELETE FROM voter WHERE voter_id = 1;

-- CASE 3 | C3 ON DELETE CASCADE (inside a transaction, rolled back)
START TRANSACTION;
SELECT (SELECT COUNT(*) FROM voter_contact     WHERE voter_id = 6) AS contacts,
       (SELECT COUNT(*) FROM identity_document WHERE voter_id = 6) AS documents;
DELETE FROM voter WHERE voter_id = 6;
SELECT (SELECT COUNT(*) FROM voter_contact     WHERE voter_id = 6) AS contacts,
       (SELECT COUNT(*) FROM identity_document WHERE voter_id = 6) AS documents;
ROLLBACK;

-- CASE 3 | C4 UNIQUE and CHECK Expected: ERROR 1062, 3819, 3819
INSERT INTO ballot (enrolment_id, nomination_id, verification_hash) VALUES (1, 2, SHA2('second vote', 256));
INSERT INTO ballot (enrolment_id, nomination_id, ballot_state, verification_hash) VALUES (5, 1, 'Maybe', SHA2('bad state', 256));
INSERT INTO voter (first_name, last_name, date_of_birth, gender, email, city, state, pin_code, member_reference_no, kyc_status)
VALUES ('Test', 'Voter', '2004-01-01', 'M', 'test.voter@mail.com', 'Patiala', 'Punjab', '147001', 'MEM-TEST-1', 'Verified');

-- CASE 3 | C5 Rule 19 trigger - roll entry (PRES) and nomination (GSEC) of different posts Expected: ERROR 1644
SELECT enrolment_id, election_id, post_code FROM electoral_roll_entry WHERE enrolment_id = 5;
SELECT nomination_id, election_id, post_code FROM nomination WHERE nomination_id = 3;
INSERT INTO ballot (enrolment_id, nomination_id, verification_hash) VALUES (5, 3, SHA2('cross-post', 256));

-- CASE 3 | C6 Functional unique index (FD13): same title same year rejected, next year accepted (rolled back)
START TRANSACTION;
INSERT INTO election (election_title, organisation_name, election_type, notification_date, nomination_start_date,
       nomination_end_date, scrutiny_date, poll_start_datetime, poll_end_datetime, counting_date,
       declared_by_admin_id, declared_on, notification_reference_no)
VALUES ('Student Council Election 2026', 'University Students Association', 'General', '2026-12-01', '2026-12-02',
        '2026-12-05', '2026-12-06', '2026-12-10 09:00:00', '2026-12-10 17:00:00', '2026-12-11', 1, '2026-12-01', 'USA/EC/2026/09');
INSERT INTO election (election_title, organisation_name, election_type, notification_date, nomination_start_date,
       nomination_end_date, scrutiny_date, poll_start_datetime, poll_end_datetime, counting_date,
       declared_by_admin_id, declared_on, notification_reference_no)
VALUES ('Student Council Election 2026', 'University Students Association', 'General', '2027-01-04', '2027-01-05',
        '2027-01-08', '2027-01-09', '2027-01-15 09:00:00', '2027-01-15 17:00:00', '2027-01-16', 1, '2027-01-04', 'USA/EC/2027/01');
ROLLBACK;

-- CASE 3 | 3.6 JOIN queries (J1 - J7)
-- CASE 3 | J1 Electoral roll of the post President with voter names and voting status (4 tables)
SELECT e.roll_serial_no AS serial, CONCAT(v.first_name, ' ', v.last_name) AS voter,
       p.post_title, el.election_title, e.has_voted_flag AS voted
  FROM electoral_roll_entry e
  JOIN voter v    ON v.voter_id = e.voter_id
  JOIN post p     ON p.election_id = e.election_id AND p.post_code = e.post_code
  JOIN election el ON el.election_id = p.election_id
 WHERE e.election_id = 1 AND e.post_code = 'PRES'
 ORDER BY e.roll_serial_no;

-- CASE 3 | J2 Every nomination with candidate, post, scrutiny officer, symbol and slogan (6 tables, LEFT JOIN)
SELECT n.nomination_id AS nom, CONCAT(c.first_name, ' ', c.last_name) AS candidate,
       p.post_title, n.nomination_status AS status, a.first_name AS scrutinised_by,
       s.symbol_name AS symbol, cp.campaign_slogan AS slogan
  FROM nomination n
  JOIN candidate c ON c.candidate_id = n.candidate_id
  JOIN post p      ON p.election_id = n.election_id AND p.post_code = n.post_code
  LEFT JOIN administrator a ON a.admin_id = n.scrutinised_by_admin_id
  LEFT JOIN campaign cp     ON cp.nomination_id = n.nomination_id
  LEFT JOIN symbol s        ON s.symbol_id = cp.symbol_id
 ORDER BY n.nomination_id;

-- CASE 3 | J3 Result sheet: declared votes vs a fresh count of valid ballots (6 tables + GROUP BY)
SELECT p.post_title, CONCAT(c.first_name, ' ', c.last_name) AS candidate,
       r.votes_secured, COUNT(b.ballot_id) AS recounted, r.rank_position AS rnk,
       r.is_winner AS winner, a.first_name AS declared_by
  FROM result r
  JOIN nomination n    ON n.nomination_id = r.nomination_id
  JOIN candidate c     ON c.candidate_id = n.candidate_id
  JOIN post p          ON p.election_id = r.election_id AND p.post_code = r.post_code
  JOIN administrator a ON a.admin_id = r.declared_by_admin_id
  LEFT JOIN ballot b   ON b.nomination_id = n.nomination_id AND b.ballot_state = 'Accepted'
 GROUP BY r.result_id, p.post_title, candidate, r.votes_secured, r.rank_position, r.is_winner, a.first_name
 ORDER BY p.post_title DESC, r.rank_position;

-- CASE 3 | J4 Turnout per post (derived attributes total_votes_polled / turnout_percentage)
SELECT el.election_title, p.post_code, COUNT(e.enrolment_id) AS on_roll,
       COUNT(b.ballot_id) AS polled,
       COALESCE(SUM(b.ballot_state = 'Accepted'), 0) AS valid,
       ROUND(100 * COUNT(b.ballot_id) / COUNT(e.enrolment_id), 1) AS turnout_pct
  FROM post p
  JOIN election el ON el.election_id = p.election_id
  LEFT JOIN electoral_roll_entry e ON e.election_id = p.election_id AND e.post_code = p.post_code
  LEFT JOIN ballot b ON b.enrolment_id = e.enrolment_id
 GROUP BY el.election_title, p.election_id, p.post_code
 ORDER BY p.election_id, p.post_code;

-- CASE 3 | J5 Receipts traced to the voter; the chosen candidate is never shown (ballot secrecy)
SELECT r.receipt_code, r.receipt_state, CONCAT(v.first_name, ' ', v.last_name) AS voter,
       e.post_code, r.delivery_channel, r.issued_at
  FROM v_vote_receipt r
  JOIN ballot b ON b.ballot_id = r.ballot_id
  JOIN electoral_roll_entry e ON e.enrolment_id = b.enrolment_id
  JOIN voter v ON v.voter_id = e.voter_id
 WHERE v.voter_id IN (1, 2)
 ORDER BY r.receipt_code;

-- CASE 3 | J6 Work done by each administrator across five tables
SELECT a.admin_id, CONCAT(a.first_name, ' ', a.last_name) AS administrator, a.admin_status,
       COALESCE(el.n, 0) AS elections, COALESCE(v.n, 0) AS voters_verified,
       COALESCE(nm.n, 0) AS scrutinised, COALESCE(an.n, 0) AS announcements
  FROM administrator a
  LEFT JOIN (SELECT declared_by_admin_id id, COUNT(*) n FROM election
              GROUP BY declared_by_admin_id) el ON el.id = a.admin_id
  LEFT JOIN (SELECT verified_by_admin_id id, COUNT(*) n FROM voter
              GROUP BY verified_by_admin_id) v ON v.id = a.admin_id
  LEFT JOIN (SELECT scrutinised_by_admin_id id, COUNT(*) n FROM nomination
              GROUP BY scrutinised_by_admin_id) nm ON nm.id = a.admin_id
  LEFT JOIN (SELECT posted_by_admin_id id, COUNT(*) n FROM announcement
              GROUP BY posted_by_admin_id) an ON an.id = a.admin_id
 ORDER BY a.admin_id;

-- CASE 3 | J7 Published campaigns with their agenda points in order
SELECT CONCAT(c.first_name, ' ', c.last_name) AS candidate, cp.post_code, s.symbol_name AS symbol,
       ap.point_no AS no, ap.agenda_point
  FROM campaign cp
  JOIN nomination n ON n.nomination_id = cp.nomination_id
  JOIN candidate c  ON c.candidate_id = n.candidate_id
  JOIN symbol s     ON s.symbol_id = cp.symbol_id
  JOIN campaign_agenda_point ap ON ap.campaign_id = cp.campaign_id
 WHERE cp.campaign_state = 'Published'
 ORDER BY cp.campaign_id, ap.point_no;

-- CASE 3 | 3.7 Lossless join and dependency preservation checks (L1 - L5)
-- CASE 3 | L1 Phase 2 BALLOT relation rebuilt through the view
SELECT ballot_id, enrolment_id AS enrolment, nomination_id AS nomination, election_id, post_code,
       cast_at_timestamp AS cast_at, ballot_state, counted_flag AS counted, is_valid FROM v_ballot;

-- CASE 3 | L2 Lossless join: no row lost, no spurious row
SELECT (SELECT COUNT(*) FROM ballot)   AS ballots_stored,
       (SELECT COUNT(*) FROM v_ballot) AS rows_rebuilt,
       (SELECT COUNT(*) FROM ballot b
          JOIN electoral_roll_entry e ON e.enrolment_id = b.enrolment_id
          JOIN nomination n ON n.nomination_id = b.nomination_id
                           AND n.election_id = e.election_id AND n.post_code = e.post_code) AS same_post_rows,
       (SELECT COUNT(*) FROM (SELECT DISTINCT * FROM v_ballot) d) AS distinct_rows;

-- CASE 3 | L3 Removed dependencies still hold (each query must return an empty set)
SELECT nomination_id   FROM v_ballot       GROUP BY nomination_id   HAVING COUNT(DISTINCT election_id, post_code) > 1;
SELECT ballot_state    FROM v_ballot       GROUP BY ballot_state    HAVING COUNT(DISTINCT is_valid) > 1;
SELECT receipt_seq_no  FROM v_vote_receipt GROUP BY receipt_seq_no  HAVING COUNT(DISTINCT receipt_state) > 1;
SELECT notification_date FROM v_election   GROUP BY notification_date HAVING COUNT(DISTINCT election_year) > 1;

-- CASE 3 | L4 Slice of the original combined relation rebuilt from 8 tables
SELECT b.ballot_id AS bal, v.first_name AS voter, el.election_title, p.post_title,
       c.first_name AS candidate, s.symbol_name AS symbol, r.votes_secured AS votes, b.ballot_state
  FROM ballot b
  JOIN electoral_roll_entry e ON e.enrolment_id = b.enrolment_id
  JOIN voter v     ON v.voter_id = e.voter_id
  JOIN post p      ON p.election_id = e.election_id AND p.post_code = e.post_code
  JOIN election el ON el.election_id = p.election_id
  JOIN nomination n ON n.nomination_id = b.nomination_id
  JOIN candidate c  ON c.candidate_id = n.candidate_id
  LEFT JOIN campaign cp ON cp.nomination_id = n.nomination_id
  LEFT JOIN symbol s    ON s.symbol_id = cp.symbol_id
  LEFT JOIN result r    ON r.nomination_id = n.nomination_id
 ORDER BY b.ballot_id;

-- CASE 3 | L5 Derived attributes restored by the views
SELECT election_id, notification_date, election_year FROM v_election;
SELECT ballot_id, receipt_seq_no, receipt_code, receipt_state FROM v_vote_receipt WHERE ballot_id <= 2;

-- CASE 4 (Phase 4 - Functions, Stored Procedures with Error Handling, Cursors, Triggers)

-- CASE 4 | F1 fn_votes_received(nomination) -> number of Accepted ballots (NULL if no such nomination)
DELIMITER //
CREATE FUNCTION fn_votes_received(p_nomination_id INT)
RETURNS INT
READS SQL DATA
BEGIN
  DECLARE v_votes INT;
  IF NOT EXISTS (SELECT 1 FROM nomination WHERE nomination_id = p_nomination_id) THEN
    RETURN NULL;
  END IF;
  SELECT COUNT(*) INTO v_votes
    FROM ballot
   WHERE nomination_id = p_nomination_id
     AND ballot_state = 'Accepted';
  RETURN v_votes;
END//
DELIMITER ;

-- CASE 4 | F2 fn_turnout_percentage(election, post) -> ballots polled / voters on roll x 100
DELIMITER //
CREATE FUNCTION fn_turnout_percentage(p_election_id INT, p_post_code VARCHAR(10))
RETURNS DECIMAL(5,2)
READS SQL DATA
BEGIN
  DECLARE v_on_roll INT DEFAULT 0;
  DECLARE v_polled  INT DEFAULT 0;
  IF NOT EXISTS (SELECT 1 FROM post
                  WHERE election_id = p_election_id AND post_code = p_post_code) THEN
    RETURN NULL;
  END IF;
  SELECT COUNT(*), COUNT(b.ballot_id)
    INTO v_on_roll, v_polled
    FROM electoral_roll_entry e
    LEFT JOIN ballot b ON b.enrolment_id = e.enrolment_id
   WHERE e.election_id = p_election_id
     AND e.post_code   = p_post_code;
  IF v_on_roll = 0 THEN
    RETURN 0.00;
  END IF;
  RETURN ROUND(100 * v_polled / v_on_roll, 2);
END//
DELIMITER ;

-- CASE 4 | T1 trg_roll_entry_eligibility (BEFORE INSERT ON electoral_roll_entry)
DELIMITER //
CREATE TRIGGER trg_roll_entry_eligibility BEFORE INSERT ON electoral_roll_entry
FOR EACH ROW
trg: BEGIN
  DECLARE v_kyc        VARCHAR(10);
  DECLARE v_account    VARCHAR(10);
  DECLARE v_dob        DATE;
  DECLARE v_min_age    SMALLINT;
  DECLARE v_poll_day   DATE;
  DECLARE v_post_state VARCHAR(20);
  DECLARE v_age        INT;
  DECLARE v_msg        VARCHAR(128);

  IF NOT EXISTS (SELECT 1 FROM voter WHERE voter_id = NEW.voter_id)
     OR NOT EXISTS (SELECT 1 FROM post
                     WHERE election_id = NEW.election_id AND post_code = NEW.post_code) THEN
    LEAVE trg;
  END IF;

  SELECT kyc_status, account_status, date_of_birth
    INTO v_kyc, v_account, v_dob
    FROM voter
   WHERE voter_id = NEW.voter_id;

  SELECT el.minimum_voting_age, DATE(p.voting_start_datetime), p.post_state
    INTO v_min_age, v_poll_day, v_post_state
    FROM post p
    JOIN election el ON el.election_id = p.election_id
   WHERE p.election_id = NEW.election_id
     AND p.post_code   = NEW.post_code;

  SET v_age = TIMESTAMPDIFF(YEAR, v_dob, v_poll_day);

  IF v_post_state NOT IN ('Draft', 'Open') THEN
    SET v_msg = CONCAT('Enrolment refused: roll of ', NEW.election_id, '/', NEW.post_code,
                       ' is frozen (post state ', v_post_state, ')');
  ELSEIF v_kyc <> 'Verified' THEN
    SET v_msg = CONCAT('Enrolment refused: voter ', NEW.voter_id, ' KYC status is ', v_kyc);
  ELSEIF v_account <> 'Active' THEN
    SET v_msg = CONCAT('Enrolment refused: voter ', NEW.voter_id, ' account is ', v_account);
  ELSEIF v_age < v_min_age THEN
    SET v_msg = CONCAT('Enrolment refused: voter ', NEW.voter_id, ' is ', v_age,
                       ', minimum voting age is ', v_min_age);
  END IF;

  IF v_msg IS NOT NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
  END IF;
END//
DELIMITER ;

-- CASE 4 | T2 trg_ballot_mark_voted (AFTER INSERT ON ballot)
DELIMITER //
CREATE TRIGGER trg_ballot_mark_voted AFTER INSERT ON ballot
FOR EACH ROW
BEGIN
  IF (SELECT has_voted_flag FROM electoral_roll_entry
       WHERE enrolment_id = NEW.enrolment_id) = 'Y' THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Ballot refused: roll entry is already marked as voted';
  END IF;
  UPDATE electoral_roll_entry
     SET has_voted_flag   = 'Y',
         ballot_issued_on = NEW.cast_at_timestamp
   WHERE enrolment_id = NEW.enrolment_id;
END//
DELIMITER ;

-- CASE 4 | P1 sp_scrutinise_nomination - stored procedure with error handling
DELIMITER //
CREATE PROCEDURE sp_scrutinise_nomination(
  IN  p_nomination_id INT,
  IN  p_admin_id      INT,
  IN  p_decision      VARCHAR(10),
  IN  p_grounds       VARCHAR(500),
  OUT p_ballot_serial INT)
MODIFIES SQL DATA
BEGIN
  DECLARE v_status      VARCHAR(10);
  DECLARE v_election_id INT;
  DECLARE v_post_code   VARCHAR(10);
  DECLARE v_elec_state  VARCHAR(15);
  DECLARE v_cand_status VARCHAR(10);
  DECLARE v_admin_state VARCHAR(10);
  DECLARE v_errno       INT;
  DECLARE v_msg         VARCHAR(512);

  DECLARE EXIT HANDLER FOR 3819
  BEGIN
    GET DIAGNOSTICS CONDITION 1 v_msg = MESSAGE_TEXT;
    ROLLBACK;
    SET p_ballot_serial = NULL;
    INSERT INTO activity_log (actor_role, actor_id, action_type, action_details,
                              affected_entity_name, affected_record_id, action_outcome, origin_address)
    VALUES (IF(p_admin_id IS NULL, 'System', 'Administrator'), p_admin_id, 'SCRUTINISE_NOMINATION',
            CONCAT('Error 3819: ', v_msg), 'NOMINATION', p_nomination_id, 'Failure',
            SUBSTRING_INDEX(USER(), '@', -1));
    SET v_msg = IF(v_msg LIKE '%chk_nomination_rejected%',
                   CONCAT('Scrutiny refused: grounds are required to reject nomination ', p_nomination_id),
                   CONCAT('Scrutiny refused: ', v_msg));
    RESIGNAL SET MESSAGE_TEXT = v_msg;
  END;

  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    GET DIAGNOSTICS CONDITION 1 v_errno = MYSQL_ERRNO, v_msg = MESSAGE_TEXT;
    ROLLBACK;
    SET p_ballot_serial = NULL;
    INSERT INTO activity_log (actor_role, actor_id, action_type, action_details,
                              affected_entity_name, affected_record_id, action_outcome, origin_address)
    VALUES (IF(p_admin_id IS NULL, 'System', 'Administrator'), p_admin_id, 'SCRUTINISE_NOMINATION',
            CONCAT('Error ', v_errno, ': ', v_msg), 'NOMINATION', p_nomination_id, 'Failure',
            SUBSTRING_INDEX(USER(), '@', -1));
    RESIGNAL;
  END;

  SET p_ballot_serial = NULL;

  IF p_decision IS NULL OR p_decision NOT IN ('Approved', 'Rejected') THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Scrutiny refused: decision must be Approved or Rejected';
  END IF;

  SET v_admin_state = (SELECT admin_status FROM administrator WHERE admin_id = p_admin_id);
  IF v_admin_state IS NULL THEN
    SET v_msg = CONCAT('Scrutiny refused: administrator ', IFNULL(p_admin_id, 'NULL'), ' does not exist');
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
  ELSEIF v_admin_state <> 'Active' THEN
    SET v_msg = CONCAT('Scrutiny refused: administrator ', p_admin_id, ' is ', v_admin_state);
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM nomination WHERE nomination_id = p_nomination_id) THEN
    SET v_msg = CONCAT('Scrutiny refused: nomination ', IFNULL(p_nomination_id, 'NULL'), ' does not exist');
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
  END IF;

  START TRANSACTION;

  SELECT n.nomination_status, n.election_id, n.post_code, el.election_state, c.candidate_status
    INTO v_status, v_election_id, v_post_code, v_elec_state, v_cand_status
    FROM nomination n
    JOIN election el ON el.election_id = n.election_id
    JOIN candidate c ON c.candidate_id = n.candidate_id
   WHERE n.nomination_id = p_nomination_id
     FOR UPDATE OF n;

  IF v_status <> 'Filed' THEN
    SET v_msg = CONCAT('Scrutiny refused: nomination ', p_nomination_id, ' is already ', v_status);
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
  END IF;
  IF v_elec_state <> 'Scrutiny' THEN
    SET v_msg = CONCAT('Scrutiny refused: election ', v_election_id, ' is in state ', v_elec_state,
                       ', not Scrutiny');
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
  END IF;
  IF p_decision = 'Approved' AND v_cand_status <> 'Active' THEN
    SET v_msg = CONCAT('Scrutiny refused: candidate is ', v_cand_status, ' and cannot be approved');
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
  END IF;

  IF p_decision = 'Approved' THEN
    SELECT COALESCE(MAX(ballot_serial_no), 0) + 1 INTO p_ballot_serial
      FROM nomination
     WHERE election_id = v_election_id
       AND post_code   = v_post_code;
  END IF;

  UPDATE nomination
     SET nomination_status       = p_decision,
         scrutinised_by_admin_id = p_admin_id,
         scrutinised_on          = NOW(),
         rejection_grounds       = IF(p_decision = 'Rejected', NULLIF(TRIM(p_grounds), ''), NULL),
         ballot_serial_no        = p_ballot_serial
   WHERE nomination_id = p_nomination_id;

  INSERT INTO activity_log (actor_role, actor_id, action_type, action_details,
                            affected_entity_name, affected_record_id, action_outcome, origin_address)
  VALUES ('Administrator', p_admin_id, 'SCRUTINISE_NOMINATION',
          IF(p_decision = 'Approved', CONCAT('Approved, ballot serial ', p_ballot_serial),
                                      CONCAT('Rejected: ', TRIM(p_grounds))),
          'NOMINATION', p_nomination_id, 'Success', SUBSTRING_INDEX(USER(), '@', -1));

  COMMIT;
END//
DELIMITER ;

-- CASE 4 | P2 sp_cast_ballot - stored procedure with error handling
DELIMITER //
CREATE PROCEDURE sp_cast_ballot(
  IN  p_enrolment_id  INT,
  IN  p_nomination_id INT,
  IN  p_channel       VARCHAR(20),
  OUT p_receipt_code  VARCHAR(40))
MODIFIES SQL DATA
BEGIN
  DECLARE v_voter_id   INT;
  DECLARE v_kyc        VARCHAR(10);
  DECLARE v_account    VARCHAR(10);
  DECLARE v_elec_state VARCHAR(15);
  DECLARE v_post_state VARCHAR(20);
  DECLARE v_start      TIMESTAMP;
  DECLARE v_end        TIMESTAMP;
  DECLARE v_nom_status VARCHAR(10);
  DECLARE v_ballot_id  BIGINT;
  DECLARE v_now        TIMESTAMP DEFAULT NOW();
  DECLARE v_errno      INT;
  DECLARE v_msg        VARCHAR(512);

  DECLARE EXIT HANDLER FOR 1062
  BEGIN
    ROLLBACK;
    SET p_receipt_code = NULL;
    SET v_msg = CONCAT('Vote refused: a ballot has already been cast on roll entry ', p_enrolment_id);
    INSERT INTO activity_log (actor_role, actor_id, action_type, action_details,
                              affected_entity_name, affected_record_id, action_outcome, origin_address)
    VALUES ('Voter', v_voter_id, 'CAST_BALLOT', CONCAT('Error 1062: ', v_msg),
            'ELECTORAL_ROLL_ENTRY', p_enrolment_id, 'Failure', SUBSTRING_INDEX(USER(), '@', -1));
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
  END;

  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    GET DIAGNOSTICS CONDITION 1 v_errno = MYSQL_ERRNO, v_msg = MESSAGE_TEXT;
    ROLLBACK;
    SET p_receipt_code = NULL;
    INSERT INTO activity_log (actor_role, actor_id, action_type, action_details,
                              affected_entity_name, affected_record_id, action_outcome, origin_address)
    VALUES (IF(v_voter_id IS NULL, 'System', 'Voter'), v_voter_id, 'CAST_BALLOT',
            CONCAT('Error ', v_errno, ': ', v_msg), 'ELECTORAL_ROLL_ENTRY', p_enrolment_id,
            'Failure', SUBSTRING_INDEX(USER(), '@', -1));
    RESIGNAL;
  END;

  SET p_receipt_code = NULL;

  IF NOT EXISTS (SELECT 1 FROM electoral_roll_entry WHERE enrolment_id = p_enrolment_id) THEN
    SET v_msg = CONCAT('Vote refused: roll entry ', IFNULL(p_enrolment_id, 'NULL'), ' does not exist');
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
  END IF;

  START TRANSACTION;

  SELECT e.voter_id, v.kyc_status, v.account_status, el.election_state, p.post_state,
         p.voting_start_datetime, p.voting_end_datetime
    INTO v_voter_id, v_kyc, v_account, v_elec_state, v_post_state, v_start, v_end
    FROM electoral_roll_entry e
    JOIN voter v     ON v.voter_id = e.voter_id
    JOIN post p      ON p.election_id = e.election_id AND p.post_code = e.post_code
    JOIN election el ON el.election_id = e.election_id
   WHERE e.enrolment_id = p_enrolment_id
     FOR UPDATE OF e;

  IF v_kyc <> 'Verified' OR v_account <> 'Active' THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Vote refused: voter account is not verified and active';
  END IF;
  IF v_elec_state <> 'Voting' OR v_post_state <> 'Voting' OR v_now NOT BETWEEN v_start AND v_end THEN
    SET v_msg = CONCAT('Vote refused: poll is not open (election ', v_elec_state,
                       ', post ', v_post_state, ')');
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
  END IF;
  SET v_nom_status = (SELECT nomination_status FROM nomination WHERE nomination_id = p_nomination_id);
  IF v_nom_status IS NULL OR v_nom_status <> 'Approved' THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Vote refused: the chosen nomination is not an approved contestant';
  END IF;

  INSERT INTO ballot (enrolment_id, nomination_id, cast_at_timestamp, ballot_state,
                      verification_hash, counted_flag)
  VALUES (p_enrolment_id, p_nomination_id, v_now, 'Accepted',
          SHA2(CONCAT_WS('|', p_enrolment_id, p_nomination_id, v_now, UUID()), 256), 'N');
  SET v_ballot_id = LAST_INSERT_ID();

  SET p_receipt_code = CONCAT('VR-', DATE_FORMAT(v_now, '%y'), '-', LPAD(v_ballot_id, 6, '0'), '-1');
  INSERT INTO vote_receipt (ballot_id, receipt_seq_no, receipt_code, issued_at,
                            verification_code, delivery_channel)
  VALUES (v_ballot_id, 1, p_receipt_code, v_now,
          LEFT(SHA2(CONCAT(p_receipt_code, '|', UUID()), 256), 16), p_channel);

  INSERT INTO activity_log (actor_role, actor_id, action_type, action_details,
                            affected_entity_name, affected_record_id, action_outcome, origin_address)
  VALUES ('Voter', v_voter_id, 'CAST_BALLOT',
          CONCAT('Ballot cast, receipt ', p_receipt_code, ' by ', p_channel),
          'ELECTORAL_ROLL_ENTRY', p_enrolment_id, 'Success', SUBSTRING_INDEX(USER(), '@', -1));

  COMMIT;
END//
DELIMITER ;

-- CASE 4 | C1 sp_enrol_eligible_voters - procedure with CURSOR cur_voters
DELIMITER //
CREATE PROCEDURE sp_enrol_eligible_voters(
  IN  p_election_id INT,
  IN  p_post_code   VARCHAR(10),
  IN  p_admin_id    INT,
  IN  p_basis       VARCHAR(200),
  OUT p_enrolled    INT,
  OUT p_skipped     INT)
MODIFIES SQL DATA
BEGIN
  DECLARE v_post_state VARCHAR(20);
  DECLARE v_serial     INT;
  DECLARE v_errno      INT;
  DECLARE v_msg        VARCHAR(512);

  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    GET DIAGNOSTICS CONDITION 1 v_errno = MYSQL_ERRNO, v_msg = MESSAGE_TEXT;
    ROLLBACK;
    SET p_enrolled = 0, p_skipped = 0;
    INSERT INTO activity_log (actor_role, actor_id, action_type, action_details,
                              affected_entity_name, affected_record_id, action_outcome, origin_address)
    VALUES (IF(p_admin_id IS NULL, 'System', 'Administrator'), p_admin_id, 'ENROL_VOTERS',
            CONCAT('Error ', v_errno, ': ', v_msg), 'POST',
            CONCAT(p_election_id, '/', p_post_code), 'Failure', SUBSTRING_INDEX(USER(), '@', -1));
    RESIGNAL;
  END;

  SET p_enrolled = 0, p_skipped = 0;

  SET v_post_state = (SELECT post_state FROM post
                       WHERE election_id = p_election_id AND post_code = p_post_code);
  IF v_post_state IS NULL THEN
    SET v_msg = CONCAT('Enrolment refused: post ', p_election_id, '/', p_post_code, ' does not exist');
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
  ELSEIF v_post_state NOT IN ('Draft', 'Open') THEN
    SET v_msg = CONCAT('Enrolment refused: roll of ', p_election_id, '/', p_post_code,
                       ' is frozen (post state ', v_post_state, ')');
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
  END IF;
  IF NOT EXISTS (SELECT 1 FROM administrator WHERE admin_id = p_admin_id AND admin_status = 'Active') THEN
    SET v_msg = CONCAT('Enrolment refused: administrator ', IFNULL(p_admin_id, 'NULL'), ' is not active');
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
  END IF;

  DROP TEMPORARY TABLE IF EXISTS tmp_enrolment_report;
  CREATE TEMPORARY TABLE tmp_enrolment_report (
    voter_id INT, voter VARCHAR(90), outcome VARCHAR(8), roll_serial INT, reason VARCHAR(128));

  START TRANSACTION;

  SELECT COALESCE(MAX(roll_serial_no), 0) INTO v_serial
    FROM electoral_roll_entry
   WHERE election_id = p_election_id AND post_code = p_post_code;

  enrol_block: BEGIN
    DECLARE v_done       TINYINT DEFAULT 0;
    DECLARE v_refused    TINYINT DEFAULT 0;
    DECLARE v_voter_id   INT;
    DECLARE v_voter_name VARCHAR(90);
    DECLARE v_reason     VARCHAR(128);

    DECLARE cur_voters CURSOR FOR
      SELECT v.voter_id, CONCAT(v.first_name, ' ', v.last_name)
        FROM voter v
       WHERE NOT EXISTS (SELECT 1 FROM electoral_roll_entry e
                          WHERE e.voter_id = v.voter_id
                            AND e.election_id = p_election_id
                            AND e.post_code = p_post_code)
       ORDER BY v.voter_id;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;

    DECLARE CONTINUE HANDLER FOR SQLSTATE '45000'
    BEGIN
      GET DIAGNOSTICS CONDITION 1 v_reason = MESSAGE_TEXT;
      SET v_refused = 1;
    END;

    OPEN cur_voters;
    voter_loop: LOOP
      FETCH cur_voters INTO v_voter_id, v_voter_name;
      IF v_done = 1 THEN
        LEAVE voter_loop;
      END IF;

      SET v_refused = 0;
      INSERT INTO electoral_roll_entry (voter_id, election_id, post_code, enrolled_by_admin_id,
                                        eligibility_basis, roll_serial_no)
      VALUES (v_voter_id, p_election_id, p_post_code, p_admin_id, p_basis, v_serial + 1);

      IF v_refused = 0 THEN
        SET v_serial = v_serial + 1, p_enrolled = p_enrolled + 1;
        INSERT INTO tmp_enrolment_report
        VALUES (v_voter_id, v_voter_name, 'Enrolled', v_serial, NULL);
      ELSE
        SET p_skipped = p_skipped + 1;
        SET v_reason = REPLACE(v_reason, 'Enrolment refused: ', '');
        INSERT INTO tmp_enrolment_report
        VALUES (v_voter_id, v_voter_name, 'Skipped', NULL, v_reason);
        INSERT INTO activity_log (actor_role, actor_id, action_type, action_details,
                                  affected_entity_name, affected_record_id, action_outcome,
                                  origin_address)
        VALUES ('Administrator', p_admin_id, 'ENROL_VOTER', CONCAT('Skipped: ', v_reason),
                'VOTER', v_voter_id, 'Failure', SUBSTRING_INDEX(USER(), '@', -1));
      END IF;
    END LOOP voter_loop;
    CLOSE cur_voters;
  END enrol_block;

  INSERT INTO activity_log (actor_role, actor_id, action_type, action_details,
                            affected_entity_name, affected_record_id, action_outcome, origin_address)
  VALUES ('Administrator', p_admin_id, 'ENROL_VOTERS',
          CONCAT(p_enrolled, ' enrolled, ', p_skipped, ' skipped'), 'POST',
          CONCAT(p_election_id, '/', p_post_code), 'Success', SUBSTRING_INDEX(USER(), '@', -1));

  COMMIT;

  SELECT voter_id, voter, outcome, roll_serial, reason
    FROM tmp_enrolment_report
   ORDER BY voter_id;
  DROP TEMPORARY TABLE tmp_enrolment_report;
END//
DELIMITER ;

-- CASE 4 | C2 sp_declare_post_result - procedure with CURSOR cur_tally (ranks, elects, refuses a tie)
DELIMITER //
CREATE PROCEDURE sp_declare_post_result(
  IN p_election_id INT,
  IN p_post_code   VARCHAR(10),
  IN p_admin_id    INT)
MODIFIES SQL DATA
BEGIN
  DECLARE v_post_state  VARCHAR(20);
  DECLARE v_seats       SMALLINT;
  DECLARE v_contestants INT DEFAULT 0;
  DECLARE v_winners     INT DEFAULT 0;
  DECLARE v_now         TIMESTAMP DEFAULT NOW();
  DECLARE v_errno       INT;
  DECLARE v_msg         VARCHAR(512);

  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    GET DIAGNOSTICS CONDITION 1 v_errno = MYSQL_ERRNO, v_msg = MESSAGE_TEXT;
    ROLLBACK;
    INSERT INTO activity_log (actor_role, actor_id, action_type, action_details,
                              affected_entity_name, affected_record_id, action_outcome, origin_address)
    VALUES (IF(p_admin_id IS NULL, 'System', 'Administrator'), p_admin_id, 'DECLARE_RESULT',
            CONCAT('Error ', v_errno, ': ', v_msg), 'POST',
            CONCAT(p_election_id, '/', p_post_code), 'Failure', SUBSTRING_INDEX(USER(), '@', -1));
    RESIGNAL;
  END;

  SET v_post_state = (SELECT post_state FROM post
                       WHERE election_id = p_election_id AND post_code = p_post_code);
  IF v_post_state IS NULL THEN
    SET v_msg = CONCAT('Declaration refused: post ', p_election_id, '/', p_post_code, ' does not exist');
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
  ELSEIF v_post_state <> 'Closed' THEN
    SET v_msg = CONCAT('Declaration refused: post ', p_election_id, '/', p_post_code,
                       ' is in state ', v_post_state, ', not Closed');
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
  END IF;
  IF NOT EXISTS (SELECT 1 FROM administrator WHERE admin_id = p_admin_id AND admin_status = 'Active') THEN
    SET v_msg = CONCAT('Declaration refused: administrator ', IFNULL(p_admin_id, 'NULL'),
                       ' is not active');
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
  END IF;

  START TRANSACTION;

  SELECT seats_available INTO v_seats
    FROM post
   WHERE election_id = p_election_id AND post_code = p_post_code
     FOR UPDATE;

  count_block: BEGIN
    DECLARE v_done   TINYINT DEFAULT 0;
    DECLARE v_nom_id INT;
    DECLARE v_votes  INT;
    DECLARE v_prev   INT DEFAULT NULL;
    DECLARE v_rank   INT DEFAULT 0;

    DECLARE cur_tally CURSOR FOR
      SELECT n.nomination_id, fn_votes_received(n.nomination_id) AS votes
        FROM nomination n
       WHERE n.election_id = p_election_id
         AND n.post_code   = p_post_code
         AND n.nomination_status = 'Approved'
       ORDER BY votes DESC, n.ballot_serial_no;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;

    OPEN cur_tally;
    tally_loop: LOOP
      FETCH cur_tally INTO v_nom_id, v_votes;
      IF v_done = 1 THEN
        LEAVE tally_loop;
      END IF;

      SET v_contestants = v_contestants + 1;
      IF v_prev IS NULL OR v_votes < v_prev THEN
        SET v_rank = v_contestants;
      END IF;
      SET v_prev = v_votes;

      INSERT INTO result (election_id, post_code, nomination_id, votes_secured, rank_position,
                          is_winner, declared_by_admin_id, declared_at, result_state)
      VALUES (p_election_id, p_post_code, v_nom_id, v_votes, v_rank,
              IF(v_rank <= v_seats, 'Y', 'N'), p_admin_id, v_now, 'Final');

      IF v_rank <= v_seats THEN
        SET v_winners = v_winners + 1;
      END IF;
    END LOOP tally_loop;
    CLOSE cur_tally;
  END count_block;

  IF v_contestants = 0 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Declaration refused: the post has no approved nominations';
  END IF;
  IF v_winners > v_seats THEN
    SET v_msg = CONCAT('Declaration refused: tie for the last seat (', v_winners,
                       ' candidates within ', v_seats, ' seat(s)); a draw of lots is needed');
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
  END IF;

  UPDATE ballot b
    JOIN electoral_roll_entry e ON e.enrolment_id = b.enrolment_id
     SET b.counted_flag = 'Y'
   WHERE e.election_id = p_election_id
     AND e.post_code   = p_post_code;

  UPDATE post
     SET post_state = 'Result Declared'
   WHERE election_id = p_election_id AND post_code = p_post_code;

  IF NOT EXISTS (SELECT 1 FROM post
                  WHERE election_id = p_election_id AND post_state <> 'Result Declared') THEN
    UPDATE election SET election_state = 'Declared' WHERE election_id = p_election_id;
  END IF;

  INSERT INTO activity_log (actor_role, actor_id, action_type, action_details,
                            affected_entity_name, affected_record_id, action_outcome, origin_address)
  VALUES ('Administrator', p_admin_id, 'DECLARE_RESULT',
          CONCAT(v_contestants, ' contestants, ', v_winners, ' elected for ', v_seats, ' seat(s)'),
          'POST', CONCAT(p_election_id, '/', p_post_code), 'Success', SUBSTRING_INDEX(USER(), '@', -1));

  COMMIT;

  SELECT r.rank_position AS rnk, CONCAT(c.first_name, ' ', c.last_name) AS candidate,
         r.votes_secured AS votes,
         ROUND(100 * r.votes_secured / NULLIF(SUM(r.votes_secured) OVER (), 0), 1) AS share_pct,
         r.is_winner AS elected
    FROM result r
    JOIN nomination n ON n.nomination_id = r.nomination_id
    JOIN candidate c  ON c.candidate_id = n.candidate_id
   WHERE r.election_id = p_election_id AND r.post_code = p_post_code
   ORDER BY r.rank_position, n.ballot_serial_no;
END//
DELIMITER ;

-- CASE 4 | Using the objects - read-only queries (safe to run any time)
-- CASE 4 | All stored routines and triggers of the database
SELECT routine_name, routine_type, sql_data_access
  FROM information_schema.routines
 WHERE routine_schema = 'votify'
 ORDER BY routine_type, routine_name;
SELECT trigger_name, action_timing AS timing, event_manipulation AS event,
       event_object_table AS on_table
  FROM information_schema.triggers
 WHERE trigger_schema = 'votify'
 ORDER BY event_object_table, action_timing, trigger_name;

-- CASE 4 | F1 test - votes of every nomination of election 1 next to the declared result
SELECT n.nomination_id AS nom, n.post_code, n.nomination_status AS status,
       fn_votes_received(n.nomination_id) AS votes, r.votes_secured AS declared
  FROM nomination n
  LEFT JOIN result r ON r.nomination_id = n.nomination_id
 WHERE n.election_id = 1
 ORDER BY n.nomination_id;
SELECT fn_votes_received(3) AS gsec_nom_3, fn_votes_received(99) AS no_such_nomination;

-- CASE 4 | F2 test - turnout of every post
SELECT p.election_id AS elec, p.post_code, p.post_title,
       fn_turnout_percentage(p.election_id, p.post_code) AS turnout_pct
  FROM post p
 ORDER BY p.election_id, p.post_code;
SELECT fn_turnout_percentage(1, 'TREAS') AS no_such_post;

-- CASE 4 | Consistency check - roll flags vs ballots, declared votes vs recount
SELECT COUNT(*) AS flag_vs_ballot_mismatches
  FROM electoral_roll_entry e
  LEFT JOIN ballot b ON b.enrolment_id = e.enrolment_id
 WHERE (e.has_voted_flag = 'Y') <> (b.ballot_id IS NOT NULL);
SELECT r.election_id AS elec, r.post_code, r.nomination_id AS nom, r.votes_secured AS declared,
       fn_votes_received(r.nomination_id) AS recounted,
       IF(r.votes_secured = fn_votes_received(r.nomination_id), 'OK', 'MISMATCH') AS check_result
  FROM result r ORDER BY r.election_id, r.post_code, r.rank_position;

-- CASE 4 | What the procedures logged
SELECT action_type, action_outcome AS outcome, COUNT(*) AS entries
  FROM activity_log WHERE log_id > 6
 GROUP BY action_type, action_outcome ORDER BY action_type, action_outcome;

-- CASE 4 | Test run of the election life cycle ** CHANGES DATA **
-- CASE 4 | T1 test - four enrolments refused, one per rule Expected: ERROR 1644 x4
SELECT voter_id, CONCAT(first_name, ' ', last_name) AS voter, kyc_status, account_status,
       TIMESTAMPDIFF(YEAR, date_of_birth, CURRENT_DATE) AS age
  FROM voter WHERE voter_id IN (3, 6, 7, 8);
INSERT INTO electoral_roll_entry (voter_id, election_id, post_code, enrolled_by_admin_id, eligibility_basis, roll_serial_no)
VALUES (6, 2, 'WARD', 2, 'Hostel resident', 3);
INSERT INTO electoral_roll_entry (voter_id, election_id, post_code, enrolled_by_admin_id, eligibility_basis, roll_serial_no)
VALUES (7, 2, 'WARD', 2, 'Hostel resident', 3);
INSERT INTO electoral_roll_entry (voter_id, election_id, post_code, enrolled_by_admin_id, eligibility_basis, roll_serial_no)
VALUES (8, 2, 'WARD', 2, 'Hostel resident', 3);
INSERT INTO electoral_roll_entry (voter_id, election_id, post_code, enrolled_by_admin_id, eligibility_basis, roll_serial_no)
VALUES (3, 1, 'PRES', 1, 'Verified member', 6);

-- CASE 4 | P1 test - stage checked first
SELECT nomination_id AS nom, candidate_id AS cand, post_code, nomination_status AS status
  FROM nomination WHERE election_id = 2;
CALL sp_scrutinise_nomination(6, 2, 'Approved', NULL, @serial);          -- Expected: ERROR 1644 (still Nomination Open)
UPDATE election SET election_state = 'Scrutiny' WHERE election_id = 2;

-- CASE 4 | P1 test - successful calls, and a CHECK error caught by handler H1
CALL sp_scrutinise_nomination(6, 2, 'Approved', NULL, @serial);
SELECT @serial AS ballot_serial_tanvi;
CALL sp_scrutinise_nomination(8, 2, 'Approved', NULL, @serial);
CALL sp_scrutinise_nomination(9, 2, 'Approved', NULL, @serial);
SELECT @serial AS ballot_serial_rohan;
CALL sp_scrutinise_nomination(7, 2, 'Rejected', ' ', @serial);           -- Expected: ERROR 3819 (blank grounds)
CALL sp_scrutinise_nomination(7, 2, 'Rejected', 'Not a hostel resident', @serial);

-- CASE 4 | P1 test - every other error is caught Expected: ERROR 1644 x4
CALL sp_scrutinise_nomination(6, 2, 'Rejected', 'Second opinion', @serial);
CALL sp_scrutinise_nomination(7, 3, 'Approved', NULL, @serial);
CALL sp_scrutinise_nomination(8, 2, 'Maybe', NULL, @serial);
CALL sp_scrutinise_nomination(99, 2, 'Approved', NULL, @serial);
SELECT @serial AS serial_after_error;

-- CASE 4 | P1 test - what was stored and logged
SELECT nomination_id AS nom, candidate_id AS cand, nomination_status AS status,
       scrutinised_by_admin_id AS by_admin, ballot_serial_no AS serial, rejection_grounds
  FROM nomination WHERE election_id = 2 ORDER BY nomination_id;
SELECT log_id, actor_id AS admin, affected_record_id AS nom, action_outcome AS outcome, action_details
  FROM activity_log WHERE action_type = 'SCRUTINISE_NOMINATION' ORDER BY log_id;

-- CASE 4 | C1 test - frozen roll refused, then the roll of WARD is built by the cursor
CALL sp_enrol_eligible_voters(1, 'PRES', 1, 'Verified member', @enrolled, @skipped);  -- Expected: ERROR 1644
SELECT enrolment_id, voter_id, roll_serial_no FROM electoral_roll_entry
 WHERE election_id = 2 AND post_code = 'WARD';
CALL sp_enrol_eligible_voters(2, 'WARD', 2, 'Hostel resident', @enrolled, @skipped);
SELECT @enrolled AS enrolled, @skipped AS skipped;
SELECT enrolment_id, voter_id, roll_serial_no AS serial, enrolled_by_admin_id AS by_admin,
       eligibility_basis, has_voted_flag AS voted
  FROM electoral_roll_entry WHERE election_id = 2 AND post_code = 'WARD' ORDER BY roll_serial_no;
SELECT log_id, action_type, affected_record_id AS rec, action_outcome AS outcome, action_details
  FROM activity_log WHERE action_type LIKE 'ENROL%' ORDER BY log_id;

-- CASE 4 | P2 test - the poll opens and a vote is cast
UPDATE election SET election_state = 'Voting' WHERE election_id = 2;
UPDATE post SET post_state = 'Voting' WHERE election_id = 2 AND post_code = 'WARD';
SELECT NOW() AS now, voting_start_datetime AS opens, voting_end_datetime AS closes, post_state
  FROM post WHERE election_id = 2 AND post_code = 'WARD';
CALL sp_cast_ballot(10, 6, 'Email', @receipt);
SELECT @receipt AS receipt_code;
SELECT enrolment_id, voter_id, has_voted_flag AS voted, ballot_issued_on
  FROM electoral_roll_entry WHERE enrolment_id = 10;

-- CASE 4 | P2 test - second ballot on the same roll entry (handler H1) Expected: ERROR 1644
CALL sp_cast_ballot(10, 8, 'Email', @receipt);
SELECT @receipt AS receipt_code;

-- CASE 4 | P2 test - every other error is caught and nothing is left behind
CALL sp_cast_ballot(12, 7, 'Email', @receipt);                -- Expected: ERROR 1644 (nomination 7 Rejected)
CALL sp_cast_ballot(12, 1, 'Email', @receipt);                -- Expected: ERROR 1644 (rule 19, other post)
CALL sp_cast_ballot(12, 6, 'Fax', @receipt);                  -- Expected: ERROR 3819 (invalid channel)
SELECT e.enrolment_id, e.has_voted_flag AS voted, COUNT(b.ballot_id) AS ballots
  FROM electoral_roll_entry e LEFT JOIN ballot b ON b.enrolment_id = e.enrolment_id
 WHERE e.enrolment_id = 12 GROUP BY e.enrolment_id, e.has_voted_flag;
CALL sp_cast_ballot(5, 1, 'Email', @receipt);                 -- Expected: ERROR 1644 (election 1 Declared)
CALL sp_cast_ballot(999, 6, 'Email', @receipt);               -- Expected: ERROR 1644 (no such roll entry)

-- CASE 4 | P2 test - the other voters
CALL sp_cast_ballot(11, 8, 'Screen', @receipt);
CALL sp_cast_ballot(12, 6, 'SMS', @receipt);
CALL sp_cast_ballot(13, 8, 'Email', @receipt);
CALL sp_cast_ballot(14, 9, 'Email', @receipt);
SELECT @receipt AS last_receipt;

-- CASE 4 | P2 test - what was stored and logged
SELECT b.ballot_id, b.enrolment_id AS enrol, e.has_voted_flag AS voted, b.ballot_state,
       b.counted_flag AS counted, r.receipt_code, r.delivery_channel AS channel
  FROM ballot b
  JOIN electoral_roll_entry e ON e.enrolment_id = b.enrolment_id
  JOIN vote_receipt r ON r.ballot_id = b.ballot_id
 WHERE e.election_id = 2 ORDER BY b.ballot_id;
SELECT log_id, actor_role AS actor, actor_id AS id, affected_record_id AS enrol,
       action_outcome AS outcome, action_details
  FROM activity_log WHERE action_type = 'CAST_BALLOT' AND log_id > 6 ORDER BY log_id;

-- CASE 4 | C2 test - a post that is not closed, and a tie for the last seat
UPDATE post SET post_state = 'Closed' WHERE election_id = 2 AND post_code = 'WARD';
UPDATE election SET election_state = 'Closed' WHERE election_id = 2;
CALL sp_declare_post_result(1, 'PRES', 1);                    -- Expected: ERROR 1644 (not Closed)
UPDATE post SET seats_available = 1 WHERE election_id = 2 AND post_code = 'WARD';
CALL sp_declare_post_result(2, 'WARD', 2);                    -- Expected: ERROR 1644 (tie for last seat)
SELECT (SELECT COUNT(*) FROM result WHERE election_id = 2) AS result_rows,
       (SELECT post_state FROM post WHERE election_id = 2 AND post_code = 'WARD') AS post_state;
UPDATE post SET seats_available = 2 WHERE election_id = 2 AND post_code = 'WARD';

-- CASE 4 | C2 test - the declaration
CALL sp_declare_post_result(2, 'WARD', 2);
CALL sp_declare_post_result(2, 'WARD', 2);                    -- Expected: ERROR 1644 (already declared)

-- CASE 4 | C2 test - what was stored
SELECT result_id, nomination_id AS nom, votes_secured AS votes, rank_position AS rnk,
       is_winner AS winner, declared_by_admin_id AS by_admin, result_state
  FROM result WHERE election_id = 2 ORDER BY rank_position, nomination_id;
SELECT el.election_state, p.post_code, p.post_state,
       SUM(b.counted_flag = 'Y') AS counted, COUNT(b.ballot_id) AS ballots,
       fn_turnout_percentage(p.election_id, p.post_code) AS turnout_pct
  FROM election el
  JOIN post p ON p.election_id = el.election_id
  LEFT JOIN electoral_roll_entry e ON e.election_id = p.election_id AND e.post_code = p.post_code
  LEFT JOIN ballot b ON b.enrolment_id = e.enrolment_id
 WHERE el.election_id = 2
 GROUP BY el.election_state, p.election_id, p.post_code, p.post_state;

-- CASE 4 | T2 test - the roll entry follows its ballot (rolled back)
START TRANSACTION;
SELECT enrolment_id, voter_id, post_code, has_voted_flag, ballot_issued_on
  FROM electoral_roll_entry WHERE enrolment_id = 5;
INSERT INTO ballot (enrolment_id, nomination_id, cast_at_timestamp, verification_hash)
VALUES (5, 1, '2026-09-20 16:45:00', SHA2('t2-test', 256));
SELECT enrolment_id, voter_id, post_code, has_voted_flag, ballot_issued_on
  FROM electoral_roll_entry WHERE enrolment_id = 5;
ROLLBACK;

-- CASE 4 | T2 test - an entry already marked as voted is refused (rolled back) Expected: ERROR 1644
START TRANSACTION;
UPDATE electoral_roll_entry
   SET has_voted_flag = 'Y', ballot_issued_on = '2026-09-20 16:30:00'
 WHERE enrolment_id = 5;
INSERT INTO ballot (enrolment_id, nomination_id, cast_at_timestamp, verification_hash)
VALUES (5, 1, '2026-09-20 16:45:00', SHA2('t2-test-2', 256));
SELECT COUNT(*) AS ballots_on_entry_5 FROM ballot WHERE enrolment_id = 5;
ROLLBACK;
SELECT has_voted_flag FROM electoral_roll_entry WHERE enrolment_id = 5;
