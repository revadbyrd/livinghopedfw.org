-- Living Hope Services address book (ADB module), version 3, for Supabase / PostgreSQL 15 or later
--
-- adb_NameIndex is the center: one row for every person, organization or group.
--   EntityTypeCode PER -> details in adb_Persons
--   EntityTypeCode ORG -> details in adb_Orgs
--   EntityTypeCode GRP -> details in adb_Groups
-- Addresses, emails, phones, websites, identifiers and milestones hang off NameID,
-- so any kind of name can have them.
--
-- To add a person or organization, insert into adb_Persons or adb_Orgs and leave NameID out: the
-- adb_NameIndex row is made for you. Or insert the adb_NameIndex row first and use its NameID.
-- Either way IndexName is written, and rewritten when the name changes.
--
-- To add a group, insert the adb_NameIndex row first, with the group's name in IndexName, then use
-- its NameID as GroupID in adb_Groups. A group's name is kept only in IndexName, exactly as typed.
--
-- A replaced name is marked IsDeleted, and its AltNameID is the NameID of the valid record.
--
-- Every Feeding Hope form also creates (or finds) its person here; see "Feeding Hope" below.
--
-- Run after supabase/migrations/20261225002743_feeding_hope.sql, which creates the staff table
-- and private.staff_role(), used by the security rules.

-- Codes -----------------------------------------------------------------------

CREATE TABLE public.sys_Codes (
    RecordGUID uuid NOT NULL DEFAULT gen_random_uuid()
    , CodeType varchar(100) NOT NULL
    , Code varchar(3) NOT NULL
    , Caption varchar(150) NULL
    , Description text NULL
    , EffBegDate timestamp(3) NOT NULL DEFAULT '1900-01-01'   -- 1/1/1900 = beginning date unknown
    , EffEndDate timestamp(3) NULL
    , NaturalOrder integer NULL
    , PRIMARY KEY (CodeType, Code)
);

INSERT INTO public.sys_Codes (CodeType, Code, Caption, EffBegDate, EffEndDate) VALUES
    ('adb.EntityType', 'PER', 'Person', '1900-01-01', NULL)
    , ('adb.EntityType', 'ORG', 'Organization', '1900-01-01', NULL)
    , ('adb.EntityType', 'GRP', 'Group', '1900-01-01', NULL);

-- State codes, needed to save the addresses on Feeding Hope forms.
-- Typed from memory; check against USPS Publication 28, Appendix B: https://pe.usps.com/text/pub28/28apb.htm
INSERT INTO public.sys_Codes (CodeType, Code, Caption) VALUES
    ('adb.State', 'AL', 'Alabama')
    , ('adb.State', 'AK', 'Alaska')
    , ('adb.State', 'AZ', 'Arizona')
    , ('adb.State', 'AR', 'Arkansas')
    , ('adb.State', 'CA', 'California')
    , ('adb.State', 'CO', 'Colorado')
    , ('adb.State', 'CT', 'Connecticut')
    , ('adb.State', 'DE', 'Delaware')
    , ('adb.State', 'DC', 'District of Columbia')
    , ('adb.State', 'FL', 'Florida')
    , ('adb.State', 'GA', 'Georgia')
    , ('adb.State', 'HI', 'Hawaii')
    , ('adb.State', 'ID', 'Idaho')
    , ('adb.State', 'IL', 'Illinois')
    , ('adb.State', 'IN', 'Indiana')
    , ('adb.State', 'IA', 'Iowa')
    , ('adb.State', 'KS', 'Kansas')
    , ('adb.State', 'KY', 'Kentucky')
    , ('adb.State', 'LA', 'Louisiana')
    , ('adb.State', 'ME', 'Maine')
    , ('adb.State', 'MD', 'Maryland')
    , ('adb.State', 'MA', 'Massachusetts')
    , ('adb.State', 'MI', 'Michigan')
    , ('adb.State', 'MN', 'Minnesota')
    , ('adb.State', 'MS', 'Mississippi')
    , ('adb.State', 'MO', 'Missouri')
    , ('adb.State', 'MT', 'Montana')
    , ('adb.State', 'NE', 'Nebraska')
    , ('adb.State', 'NV', 'Nevada')
    , ('adb.State', 'NH', 'New Hampshire')
    , ('adb.State', 'NJ', 'New Jersey')
    , ('adb.State', 'NM', 'New Mexico')
    , ('adb.State', 'NY', 'New York')
    , ('adb.State', 'NC', 'North Carolina')
    , ('adb.State', 'ND', 'North Dakota')
    , ('adb.State', 'OH', 'Ohio')
    , ('adb.State', 'OK', 'Oklahoma')
    , ('adb.State', 'OR', 'Oregon')
    , ('adb.State', 'PA', 'Pennsylvania')
    , ('adb.State', 'RI', 'Rhode Island')
    , ('adb.State', 'SC', 'South Carolina')
    , ('adb.State', 'SD', 'South Dakota')
    , ('adb.State', 'TN', 'Tennessee')
    , ('adb.State', 'TX', 'Texas')
    , ('adb.State', 'UT', 'Utah')
    , ('adb.State', 'VT', 'Vermont')
    , ('adb.State', 'VA', 'Virginia')
    , ('adb.State', 'WA', 'Washington')
    , ('adb.State', 'WV', 'West Virginia')
    , ('adb.State', 'WI', 'Wisconsin')
    , ('adb.State', 'WY', 'Wyoming')
    , ('adb.State', 'AS', 'American Samoa')
    , ('adb.State', 'GU', 'Guam')
    , ('adb.State', 'MP', 'Northern Mariana Islands')
    , ('adb.State', 'PR', 'Puerto Rico')
    , ('adb.State', 'VI', 'Virgin Islands')
    , ('adb.State', 'AA', 'Armed Forces Americas')
    , ('adb.State', 'AE', 'Armed Forces Europe')
    , ('adb.State', 'AP', 'Armed Forces Pacific');

-- Every column ending in Code (except ZipCode, which is not a list) is tied to one CodeType.
-- A code is only unique within its CodeType, so each of those columns has a fixed companion
-- column ending in CodeType, and the foreign key checks the pair. The companion fills itself in.
-- A code that is in use cannot be deleted or renamed; retire it with EffEndDate.

-- Names -----------------------------------------------------------------------

CREATE TABLE public.adb_NameIndex (
    RecordGUID uuid NOT NULL DEFAULT gen_random_uuid()
    , NameID integer GENERATED BY DEFAULT AS IDENTITY PRIMARY KEY
    , IndexName varchar(255) NULL
    , EntityTypeCode varchar(3) NOT NULL
    , EntityTypeCodeType varchar(100) GENERATED ALWAYS AS ('adb.EntityType') STORED
    , IsDeleted boolean NOT NULL DEFAULT false
    , AltNameID integer NULL REFERENCES public.adb_NameIndex (NameID) ON DELETE SET NULL
    , MatchKey varchar(255) NULL
    -- The website sign-in this person uses, if any. It decides which entry a client may see and edit.
    , AccountID uuid NULL REFERENCES auth.users (id) ON DELETE SET NULL
    , CHECK (AltNameID <> NameID)
    , CHECK (AltNameID IS NULL OR IsDeleted)
    , CHECK (AccountID IS NULL OR EntityTypeCode = 'PER')
    , CHECK (EntityTypeCode <> 'GRP' OR btrim(coalesce(IndexName, '')) <> '')   -- a group's only name
    , UNIQUE (NameID, EntityTypeCode)
    , FOREIGN KEY (EntityTypeCodeType, EntityTypeCode) REFERENCES public.sys_Codes (CodeType, Code)
);

-- In the three detail tables EntityTypeCode is fixed, so a person's details
-- can only be attached to a PER name, an organization's to ORG and a group's to GRP.

CREATE TABLE public.adb_Persons (
    RecordGUID uuid NOT NULL DEFAULT gen_random_uuid()
    , NameID integer NOT NULL PRIMARY KEY
    , EntityTypeCode varchar(3) GENERATED ALWAYS AS ('PER') STORED
    , Title varchar(25) NULL
    , FirstName varchar(30) NULL
    , MiddleName varchar(30) NULL
    , LastName varchar(30) NULL
    , Generation varchar(10) NULL
    , Suffix varchar(10) NULL
    , PronounPrefCode varchar(3) NULL
    , PronounPrefCodeType varchar(100) GENERATED ALWAYS AS ('adb.PronounPref') STORED
    , CalledName varchar(30) NULL
    , Pronunciation varchar(150) NULL
    , PictureURL varchar(255) NULL
    , BestTimeToContact varchar(50) NULL
    , Description text NULL
    , CHECK (btrim(concat(FirstName, LastName)) <> '')
    , FOREIGN KEY (NameID, EntityTypeCode) REFERENCES public.adb_NameIndex (NameID, EntityTypeCode) ON DELETE CASCADE
    , FOREIGN KEY (PronounPrefCodeType, PronounPrefCode) REFERENCES public.sys_Codes (CodeType, Code)
);

CREATE TABLE public.adb_Orgs (
    RecordGUID uuid NOT NULL DEFAULT gen_random_uuid()
    , NameID integer NOT NULL PRIMARY KEY
    , EntityTypeCode varchar(3) GENERATED ALWAYS AS ('ORG') STORED
    , Org varchar(150) NOT NULL CHECK (btrim(Org) <> '')
    , Caption varchar(50) NULL
    , Description text NULL
    , FiscalYearBegin date NULL
    , FiscalYearEnd date NULL
    , OrgClassCode varchar(3) NULL
    , OrgClassCodeType varchar(100) GENERATED ALWAYS AS ('adb.OrgClass') STORED
    , OrgTypeCode varchar(3) NULL
    , OrgTypeCodeType varchar(100) GENERATED ALWAYS AS ('adb.OrgType') STORED
    , LogoURL varchar(255) NULL
    , FOREIGN KEY (NameID, EntityTypeCode) REFERENCES public.adb_NameIndex (NameID, EntityTypeCode) ON DELETE CASCADE
    , FOREIGN KEY (OrgClassCodeType, OrgClassCode) REFERENCES public.sys_Codes (CodeType, Code)
    , FOREIGN KEY (OrgTypeCodeType, OrgTypeCode) REFERENCES public.sys_Codes (CodeType, Code)
);

-- GroupID is the group's own NameID in adb_NameIndex, where its name is (IndexName).
-- OwnerID is the NameID of the person or organization that runs the group.
CREATE TABLE public.adb_Groups (
    RecordGUID uuid NOT NULL DEFAULT gen_random_uuid()
    , GroupID integer NOT NULL PRIMARY KEY
    , EntityTypeCode varchar(3) GENERATED ALWAYS AS ('GRP') STORED
    , OwnerID integer NULL REFERENCES public.adb_NameIndex (NameID) ON DELETE SET NULL
    , Description varchar(255) NULL
    , UNIQUE (GroupID, OwnerID)
    , FOREIGN KEY (GroupID, EntityTypeCode) REFERENCES public.adb_NameIndex (NameID, EntityTypeCode) ON DELETE CASCADE
);

-- Contact details -------------------------------------------------------------

CREATE TABLE public.adb_Addresses (
    RecordGUID uuid NOT NULL DEFAULT gen_random_uuid()
    , NameID integer NOT NULL REFERENCES public.adb_NameIndex (NameID) ON DELETE CASCADE
    , AddressID integer GENERATED BY DEFAULT AS IDENTITY PRIMARY KEY
    , Address1 varchar(150) NULL
    , Address2 varchar(150) NULL
    , AddressForeign varchar(150) NULL
    , City varchar(30) NULL
    , StateCode varchar(2) NULL
    , StateCodeType varchar(100) GENERATED ALWAYS AS ('adb.State') STORED
    , ZipCode varchar(10) NULL   -- was 9; 75208-1234 needs 10
    , CountryCode varchar(3) NULL
    , CountryCodeType varchar(100) GENERATED ALWAYS AS ('adb.Country') STORED
    , AddressTypeCode varchar(3) NULL
    , AddressTypeCodeType varchar(100) GENERATED ALWAYS AS ('adb.AddressType') STORED
    , Caption varchar(50) NULL
    , IsPreferred boolean NULL
    , FOREIGN KEY (StateCodeType, StateCode) REFERENCES public.sys_Codes (CodeType, Code)
    , FOREIGN KEY (CountryCodeType, CountryCode) REFERENCES public.sys_Codes (CodeType, Code)
    , FOREIGN KEY (AddressTypeCodeType, AddressTypeCode) REFERENCES public.sys_Codes (CodeType, Code)
);

CREATE TABLE public.adb_Emails (
    RecordGUID uuid NOT NULL DEFAULT gen_random_uuid()
    , NameID integer NOT NULL REFERENCES public.adb_NameIndex (NameID) ON DELETE CASCADE
    , EmailID integer GENERATED BY DEFAULT AS IDENTITY PRIMARY KEY
    , Email varchar(255) NULL
    , EmailTypeCode varchar(3) NULL
    , EmailTypeCodeType varchar(100) GENERATED ALWAYS AS ('adb.EmailType') STORED
    , Caption varchar(50) NULL
    , IsPreferred boolean NULL
    , UNIQUE (EmailID, NameID)
    , FOREIGN KEY (EmailTypeCodeType, EmailTypeCode) REFERENCES public.sys_Codes (CodeType, Code)
);

-- A phone's CountryCode is the dialing code (1 for the United States),
-- so it has its own list, separate from the country list for addresses.
CREATE TABLE public.adb_Phones (
    RecordGUID uuid NOT NULL DEFAULT gen_random_uuid()
    , NameID integer NOT NULL REFERENCES public.adb_NameIndex (NameID) ON DELETE CASCADE
    , PhoneID integer GENERATED BY DEFAULT AS IDENTITY PRIMARY KEY
    , CountryCode varchar(3) NULL
    , CountryCodeType varchar(100) GENERATED ALWAYS AS ('adb.PhoneCountry') STORED
    , Phone varchar(20) NULL
    , PhoneExt varchar(10) NULL
    , PhoneTypeCode varchar(3) NULL
    , PhoneTypeCodeType varchar(100) GENERATED ALWAYS AS ('adb.PhoneType') STORED
    , Caption varchar(50) NULL
    , IsPreferred boolean NULL
    , OnDNCRegistry boolean NULL
    , UNIQUE (PhoneID, NameID)
    , FOREIGN KEY (CountryCodeType, CountryCode) REFERENCES public.sys_Codes (CodeType, Code)
    , FOREIGN KEY (PhoneTypeCodeType, PhoneTypeCode) REFERENCES public.sys_Codes (CodeType, Code)
);

CREATE TABLE public.adb_Websites (
    RecordGUID uuid NOT NULL DEFAULT gen_random_uuid()
    , NameID integer NOT NULL REFERENCES public.adb_NameIndex (NameID) ON DELETE CASCADE
    , WebsiteID integer GENERATED BY DEFAULT AS IDENTITY PRIMARY KEY
    , URL varchar(255) NULL
    , WebsiteTypeCode varchar(3) NULL
    , WebsiteTypeCodeType varchar(100) GENERATED ALWAYS AS ('adb.WebsiteType') STORED
    , Caption varchar(50) NULL
    , Username varchar(100) NULL
    , IsPreferred boolean NULL
    , FOREIGN KEY (WebsiteTypeCodeType, WebsiteTypeCode) REFERENCES public.sys_Codes (CodeType, Code)
);

-- Membership numbers and other identifiers, for information only. Identifier is plain text that
-- every staff role can read, so do not store Social Security numbers in it.
CREATE TABLE public.adb_Identifiers (
    RecordGUID uuid NOT NULL DEFAULT gen_random_uuid()
    , NameID integer NOT NULL REFERENCES public.adb_NameIndex (NameID) ON DELETE CASCADE
    , IdentifierID integer GENERATED BY DEFAULT AS IDENTITY PRIMARY KEY
    , IdentifierTypeCode varchar(3) NULL
    , IdentifierTypeCodeType varchar(100) GENERATED ALWAYS AS ('adb.IdentifierType') STORED
    , Caption varchar(50) NULL
    , Identifier varchar(20) NULL
    , FOREIGN KEY (IdentifierTypeCodeType, IdentifierTypeCode) REFERENCES public.sys_Codes (CodeType, Code)
);

CREATE TABLE public.adb_Milestones (
    RecordGUID uuid NOT NULL DEFAULT gen_random_uuid()
    , MilestoneID integer GENERATED BY DEFAULT AS IDENTITY PRIMARY KEY
    , NameID integer NOT NULL REFERENCES public.adb_NameIndex (NameID) ON DELETE CASCADE
    , MilestoneTypeCode varchar(3) NULL
    , MilestoneTypeCodeType varchar(100) GENERATED ALWAYS AS ('adb.MilestoneType') STORED
    , Caption varchar(150) NULL
    , MilestoneDate timestamp(3) NULL
    , DateSeq double precision NULL
    , FOREIGN KEY (MilestoneTypeCodeType, MilestoneTypeCode) REFERENCES public.sys_Codes (CodeType, Code)
);

-- Group members ---------------------------------------------------------------

-- Each row is one member (NameID) of one group (GroupID).
-- GroupOwnerID may be left empty; if filled in, it must match the group's OwnerID, and follows it.
-- The default email and phone must belong to that member.
CREATE TABLE public.adb_GroupLists (
    RecordGUID uuid NOT NULL DEFAULT gen_random_uuid()
    , GroupListID integer GENERATED BY DEFAULT AS IDENTITY PRIMARY KEY
    , GroupOwnerID integer NULL
    , GroupID integer NOT NULL REFERENCES public.adb_Groups (GroupID) ON DELETE CASCADE
    , NameID integer NOT NULL REFERENCES public.adb_NameIndex (NameID) ON DELETE CASCADE
    , EmailID_Default integer NULL
    , PhoneID_Default integer NULL
    , UNIQUE (GroupID, NameID)
    , CHECK (GroupID <> NameID)
    , FOREIGN KEY (GroupID, GroupOwnerID) REFERENCES public.adb_Groups (GroupID, OwnerID) ON UPDATE CASCADE ON DELETE CASCADE
    , FOREIGN KEY (EmailID_Default, NameID) REFERENCES public.adb_Emails (EmailID, NameID) ON DELETE SET NULL (EmailID_Default)
    , FOREIGN KEY (PhoneID_Default, NameID) REFERENCES public.adb_Phones (PhoneID, NameID) ON DELETE SET NULL (PhoneID_Default)
);

CREATE INDEX ON public.adb_NameIndex (IndexName);
CREATE INDEX ON public.adb_NameIndex (AltNameID);
CREATE INDEX ON public.adb_NameIndex (MatchKey);
CREATE UNIQUE INDEX ON public.adb_NameIndex (AccountID) WHERE NOT IsDeleted;
CREATE INDEX ON public.adb_Groups (OwnerID);
CREATE INDEX ON public.adb_Addresses (NameID);
CREATE INDEX ON public.adb_Emails (NameID);
CREATE INDEX ON public.adb_Phones (NameID);
CREATE INDEX ON public.adb_Websites (NameID);
CREATE INDEX ON public.adb_Identifiers (NameID);
CREATE INDEX ON public.adb_Milestones (NameID);
CREATE INDEX ON public.adb_GroupLists (NameID);

-- MatchKey --------------------------------------------------------------------

-- The MatchKey functions, converted from SQL Server, with the eight word lists merged into one.
-- As there, upper and lower case match, and text is cut at 255 characters.

-- SQL Server's SOUNDEX (compatibility level 110 or higher). PostgreSQL's own soundex, in the
-- fuzzystrmatch extension, differs: it does not stop at a digit or apostrophe, and it codes
-- letters on either side of an H or W twice. Text that does not start with a letter gives 0000.
CREATE FUNCTION private.adb_soundex(word text) RETURNS text
LANGUAGE plpgsql IMMUTABLE STRICT SET search_path = ''
AS $$
DECLARE
  letters text := substring(upper(word) FROM '^[A-Z]*');
  letter text;
  code text;
  last_code text;
  result text;
BEGIN
  IF letters = '' THEN RETURN '0000'; END IF;
  FOREACH letter IN ARRAY string_to_array(letters, NULL) LOOP
    code := translate(letter, 'BFPVCGJKQSXZDTLMNRAEIOUYHW', '11112222222233455600000099');
    IF result IS NULL THEN
      result := letter;
      last_code := code;
    ELSIF code <> '9' THEN   -- H and W do not separate letters that share a code; vowels do
      IF code <> '0' AND code <> last_code THEN result := result || code; END IF;
      last_code := code;
    END IF;
  END LOOP;
  RETURN rpad(left(result, 4), 4, '0');
END $$;

-- Drops apostrophes, straight or curly, so O'Neal becomes ONeal. Drops [ ] , & and turns
-- / - . + ( ) between letters, digits or spaces into a space. Everything else stays.
CREATE FUNCTION private.ufnc_StripIt(RawText text, KeepSpaces boolean DEFAULT false) RETURNS varchar(255)
LANGUAGE plpgsql IMMUTABLE SET search_path = ''
AS $$
DECLARE
  source text := translate(left(RawText, 255), '''‘’', '');
  -- % and _ count as letters because they are wildcards in the original's LIKE tests.
  alphanumeric constant text := '^[A-Za-z0-9 %_]?$';
  curr text;
  before_ok boolean;
  after_ok boolean;
  new_text text;
BEGIN
  FOR i IN 1 .. coalesce(length(rtrim(source)), 0) LOOP
    curr := substr(source, i, 1);
    CONTINUE WHEN curr IN ('[', ']', ',', '&');
    before_ok := i = 1 OR substr(source, i - 1, 1) ~ alphanumeric;
    after_ok := substr(source, i + 1, 1) ~ alphanumeric;
    IF curr ~ '[-/.+()%_ ]' AND before_ok AND after_ok THEN curr := ' '; END IF;
    CONTINUE WHEN curr = ' ' AND NOT KeepSpaces AND (before_ok OR after_ok);
    new_text := concat(new_text, curr);
  END LOOP;
  RETURN new_text;
END $$;

-- One word list in place of the eight ufnc_TextAlgorithm functions. Each word is looked up once,
-- so one replacement can never be changed again by another. The longest entry wins:
-- NEW YORK is found before NEW. A word appears once among the first names and once among the rest, at most.
-- Entries ending in 1 are first names and nicknames; the rest end in 0. For a person (PER) only
-- the first names are used, and only after the comma, so every last name keeps its own sound. For any
-- other type only the rest are used, and that includes any type added later. With no type, the whole list is used.
-- A code that starts with = is a state, and goes into the key as it is: NY, not Soundex of NY.
CREATE FUNCTION private.ufnc_TextAlgorithm(RawText text, EntityTypeCode text DEFAULT NULL) RETURNS varchar(255)
LANGUAGE plpgsql IMMUTABLE SET search_path = ''
AS $$
DECLARE
  remaining text := btrim(left(RawText, 255));
  remaining_upper text;
  found_word text;
  found_code text;
  new_text text := '';
BEGIN
  WHILE remaining <> '' LOOP
    remaining_upper := upper(remaining) || ' ';
    SELECT w.word, w.code INTO found_word, found_code
    FROM (VALUES
      -- Articles and company words, taken out
      ('A', '', 0), ('AN', '', 0), ('AND', '', 0), ('CMP', '', 0), ('CO', '', 0), ('COMP', '', 0)
      , ('COMPANIES', '', 0), ('COMPANY', '', 0), ('INC', '', 0), ('INCORPORATED', '', 0), ('LLC', '', 0)
      , ('OF', '', 0), ('THE', '', 0)
      -- States and territories
      , ('AK', '=AK', 0), ('AL', '=AL', 0), ('ALA', '=AL', 0), ('ALABAMA', '=AL', 0), ('ALASKA', '=AK', 0)
      , ('AM SAMOA', '=AS', 0), ('AMERICAN SAMOA', '=AS', 0), ('AR', '=AR', 0), ('ARIZONA', '=AZ', 0)
      , ('ARK', '=AR', 0), ('ARKANSAS', '=AR', 0), ('AS', '=AS', 0), ('AZ', '=AZ', 0), ('CA', '=CA', 0)
      , ('CAL', '=CA', 0), ('CALI', '=CA', 0), ('CALIFORNIA', '=CA', 0), ('COL', '=CO', 0), ('COLO', '=CO', 0)
      , ('COLORADO', '=CO', 0), ('CONNECTICUT', '=CT', 0), ('CT', '=CT', 0), ('DC', '=DC', 0), ('DE', '=DE', 0)
      , ('DELAWARE', '=DE', 0), ('DISTRICT OF COLUMBIA', '=DC', 0), ('FEDERATED STATES OF MICRONESIA', '=FM', 0)
      , ('FL', '=FL', 0), ('FLORIDA', '=FL', 0), ('FM', '=FM', 0), ('GA', '=GA', 0), ('GEORGIA', '=GA', 0)
      , ('GU', '=GU', 0), ('GUAM', '=GU', 0), ('HAWAII', '=HI', 0), ('HI', '=HI', 0), ('IA', '=IA', 0)
      , ('ID', '=ID', 0), ('IDAHO', '=ID', 0), ('IL', '=IL', 0), ('ILLINOIS', '=IL', 0), ('IN', '=IN', 0)
      , ('INDIANA', '=IN', 0), ('IOWA', '=IA', 0), ('KANSAS', '=KS', 0), ('KENTUCKY', '=KY', 0), ('KS', '=KS', 0)
      , ('KY', '=KY', 0), ('LA', '=LA', 0), ('LOUISIANA', '=LA', 0), ('MA', '=MA', 0), ('MAINE', '=ME', 0)
      , ('MARSHALL ISLANDS', '=MH', 0), ('MARYLAND', '=MD', 0), ('MASSACHUSETTS', '=MA', 0), ('MD', '=MD', 0)
      , ('ME', '=ME', 0), ('MH', '=MH', 0), ('MI', '=MI', 0), ('MICHIGAN', '=MI', 0), ('MINNESOTA', '=MN', 0)
      , ('MISSISSIPPI', '=MS', 0), ('MISSOURI', '=MO', 0), ('MN', '=MN', 0), ('MO', '=MO', 0)
      , ('MONTANA', '=MT', 0), ('MP', '=MP', 0), ('N CAROLINA', '=NC', 0), ('N DAKOTA', '=ND', 0)
      , ('N MARIANA ISLANDS', '=MP', 0), ('NC', '=NC', 0), ('ND', '=ND', 0), ('NEBRASKA', '=NE', 0)
      , ('NEVADA', '=NV', 0), ('NEW HAMPSHIRE', '=NH', 0), ('NEW JERSEY', '=NJ', 0), ('NEW MEXICO', '=NM', 0)
      , ('NEW YORK', '=NY', 0), ('NH', '=NH', 0), ('NJ', '=NJ', 0), ('NM', '=NM', 0), ('NORTH CAROLINA', '=NC', 0)
      , ('NORTH DAKOTA', '=ND', 0), ('NORTHERN MARIANA ISLANDS', '=MP', 0), ('NV', '=NV', 0), ('NY', '=NY', 0)
      , ('OH', '=OH', 0), ('OHIO', '=OH', 0), ('OK', '=OK', 0), ('OKLAHOMA', '=OK', 0), ('OR', '=OR', 0)
      , ('OREGON', '=OR', 0), ('PA', '=PA', 0), ('PALAU', '=PW', 0), ('PENNSYLVANIA', '=PA', 0), ('PR', '=PR', 0)
      , ('PUERTO RICO', '=PR', 0), ('PW', '=PW', 0), ('RHODE ISLAND', '=RI', 0), ('RI', '=RI', 0)
      , ('S CAROLINA', '=SC', 0), ('S DAKOTA', '=SD', 0), ('SC', '=SC', 0), ('SD', '=SD', 0)
      , ('SOUTH CAROLINA', '=SC', 0), ('SOUTH DAKOTA', '=SD', 0), ('TENNESSEE', '=TN', 0), ('TEX', '=TX', 0)
      , ('TEXAS', '=TX', 0), ('TN', '=TN', 0), ('TX', '=TX', 0), ('UT', '=UT', 0), ('UTAH', '=UT', 0)
      , ('VA', '=VA', 0), ('VERMONT', '=VT', 0), ('VI', '=VI', 0), ('VIRGIN ISLANDS', '=VI', 0)
      , ('VIRGINIA', '=VA', 0), ('VT', '=VT', 0), ('W VIRGINIA', '=WV', 0), ('WA', '=WA', 0)
      , ('WASHINGTON', '=WA', 0), ('WASHINGTON D C', '=DC', 0), ('WEST VIRGINIA', '=WV', 0), ('WI', '=WI', 0)
      , ('WISCONSIN', '=WI', 0), ('WV', '=WV', 0), ('WYOMING', '=WY', 0)
      -- Titles
      , ('APOSTLE', 'TTAP', 0), ('ATTORNEY', 'TTATTY', 0), ('ATTY', 'TTATTY', 0), ('BISHOP', 'TTBSH', 0)
      , ('BRO', 'TTB', 0), ('BROTHER', 'TTB', 0), ('CAPT', 'TTSCPT', 0), ('CAPTAIN', 'TTSCPT', 0)
      , ('CHANCELLOR', 'TTCHL', 0), ('CHIEF', 'TTSCHF', 0), ('COACH', 'TTCOA', 0), ('COLONEL', 'TTSCOL', 0)
      , ('COMMISSIONER', 'TTCOM', 0), ('COMMISSIONOR', 'TTCOM', 0), ('DEAN', 'TTDN', 0), ('DOCTOR', 'TTDR', 0)
      , ('DR', 'TTDR', 0), ('ELDER', 'TTSELD', 0), ('EVANG', 'TTEV', 0), ('EVANGELIST', 'TTEV', 0)
      , ('FATHER', 'TTF', 0), ('FR', 'TTF', 0), ('GEN', 'TTGEN', 0), ('GENERAL', 'TTGEN', 0), ('GOV', 'TTGOV', 0)
      , ('GOVERNOR', 'TTGOV', 0), ('HON', 'TTHON', 0), ('HONORABLE', 'TTHON', 0), ('JUDGE', 'TTJDG', 0)
      , ('JUSTICE', 'TTJDG', 0), ('KING', 'TTRK', 0), ('LEUT', 'TTLT', 0), ('LIEUTENANT', 'TTLT', 0)
      , ('LT', 'TTLT', 0), ('MASTER', 'TTMR', 0), ('MAYOR', 'TTMYR', 0), ('MIN', 'TTMIN', 0)
      , ('MINISTER', 'TTMIN', 0), ('MISS', 'TTMS', 0), ('MISTER', 'TTMR', 0), ('MISTRESS', 'TTMS', 0)
      , ('MOTHER', 'TTM', 0), ('MR', 'TTMR', 0), ('MRS', 'TTMS', 0), ('MS', 'TTMS', 0), ('MYR', 'TTMYR', 0)
      , ('NURSE', 'TTNS', 0), ('OFC', 'TTOFC', 0), ('OFFICER', 'TTOFC', 0), ('PASTOR', 'TTPST', 0)
      , ('POPE', 'TTPP', 0), ('PRES', 'TTPR', 0), ('PRESIDENT', 'TTPR', 0), ('PRINCE', 'TTRP', 0)
      , ('PRINCESS', 'TTRP', 0), ('PROF', 'TTPRO', 0), ('PROFESSOR', 'TTPRO', 0), ('PROPHET', 'TTPRO', 0)
      , ('QUEEN', 'TTRQ', 0), ('RABBI', 'TTRAB', 0), ('REP', 'TTREP', 0), ('REPRESENTATIVE', 'TTREP', 0)
      , ('REV', 'TTREV', 0), ('REVEREND', 'TTREV', 0), ('SCTY', 'TTSEC', 0), ('SEC', 'TTSEC', 0)
      , ('SECRETARY', 'TTSEC', 0), ('SEN', 'TTSEN', 0), ('SENATOR', 'TTSEN', 0), ('SERGEANT', 'TTSGT', 0)
      , ('SGT', 'TTSGT', 0), ('SIS', 'TTS', 0), ('SISTER', 'TTS', 0), ('SPEAKER', 'TTSPK', 0), ('SPK', 'TTSPK', 0)
      , ('SUPERINTENDANT', 'TTSPT', 0), ('SUPERINTENDENT', 'TTSPT', 0), ('SUPT', 'TTSPT', 0), ('TEACHER', 'TTT', 0)
      -- First names and nicknames
      , ('AARON', 'A650', 1), ('ABBEY', 'A416', 1), ('ADAM', 'A350', 1), ('ADAMS', 'A350', 1)
      , ('ADDISON', 'A325', 1), ('AIRIEL', 'A640', 1), ('AKEELA', 'A240', 1), ('AKEELAH', 'A240', 1)
      , ('AL', 'A400', 1), ('ALAN', 'A450', 1), ('ALB', 'A416', 1), ('ALBERT', 'A416', 1), ('ALBERTA', 'A416', 1)
      , ('ALEJANDRO', 'A420', 1), ('ALEX', 'A420', 1), ('ALEXANDER', 'A420', 1), ('ALEXANDRA', 'A420', 1)
      , ('ALEXANDRIA', 'A420', 1), ('ALFIE', 'F630', 1), ('ALFRED', 'F630', 1), ('ALFREDA', 'F630', 1)
      , ('ALIN', 'A450', 1), ('ALISON', 'A425', 1), ('ALLAN', 'A450', 1), ('ALLEN', 'A450', 1)
      , ('ALLEY', 'A425', 1), ('ALLEYSON', 'A425', 1), ('ALLIE', 'A425', 1), ('ALLY', 'A425', 1)
      , ('ALLYSON', 'A425', 1), ('ANDERSON', 'A536', 1), ('ANDREW', 'A536', 1), ('ANDY', 'A536', 1)
      , ('ANGEL', 'A524', 1), ('ANGELA', 'A524', 1), ('ANGELEAH', 'A524', 1), ('ANGELIA', 'A524', 1)
      , ('ANGELICA', 'A524', 1), ('ANGELIQUE', 'A524', 1), ('ANGELISA', 'A524', 1), ('ANGELO', 'A524', 1)
      , ('ANGH', 'A524', 1), ('ANGIE', 'A524', 1), ('ANN', 'A530', 1), ('ANNE', 'A530', 1), ('ANNETTE', 'A530', 1)
      , ('ANNIE', 'A530', 1), ('ANNTOINETE', 'T530', 1), ('ANTHONY', 'A535', 1), ('ANTOINETTE', 'T530', 1)
      , ('ANTON', 'A535', 1), ('ANTONE', 'A535', 1), ('ANTONETTE', 'T530', 1), ('AQUILA', 'A240', 1)
      , ('AQUILLA', 'A240', 1), ('ARCHIBOLD', 'A620', 1), ('ARCHIE', 'A620', 1), ('ARIAL', 'A640', 1)
      , ('ARNET', 'A530', 1), ('ARNETA', 'A530', 1), ('ARNETTA', 'A530', 1), ('ARNETTE', 'A530', 1)
      , ('ARNIE', 'A654', 1), ('ARNOLD', 'A654', 1), ('ARON', 'A650', 1), ('ARRIANNA', 'A640', 1)
      , ('ART', 'A636', 1), ('ARTHUR', 'A636', 1), ('ARTIE', 'A636', 1), ('ARTURO', 'A636', 1)
      , ('AUTHOR', 'A636', 1), ('BAILEY', 'B400', 1), ('BAKER', 'B260', 1), ('BARBARA', 'B616', 1)
      , ('BARBERA', 'B616', 1), ('BARBI', 'B616', 1), ('BARBIE', 'B616', 1), ('BARBRA', 'B616', 1)
      , ('BARBY', 'B616', 1), ('BELINDA', 'L530', 1), ('BERT', 'A416', 1), ('BERTHA', 'A416', 1)
      , ('BETTIE', 'B300', 1), ('BETTY', 'B300', 1), ('BILL', 'W450', 1), ('BOB', 'R163', 1), ('BOBBIE', 'R163', 1)
      , ('BOBBY', 'R163', 1), ('BYRD', 'B630', 1), ('DAVE', 'D130', 1), ('DAVID', 'D130', 1), ('DON', 'D543', 1)
      , ('DONALD', 'D543', 1), ('DONALDSON', 'D543', 1), ('DONALSON', 'D543', 1), ('DONNIE', 'D543', 1)
      , ('DONNY', 'D543', 1), ('DREW', 'A536', 1), ('FEDDIE', 'F630', 1), ('FRED', 'F630', 1), ('FREDA', 'F630', 1)
      , ('FREDDIE', 'F630', 1), ('FREDERICK', 'F630', 1), ('FREDRICK', 'F630', 1), ('JOAN', 'J510', 1)
      , ('JOHN', 'J500', 1), ('JOHNATHAN', 'J500', 1), ('JOHNS', 'J500', 1), ('JON', 'J500', 1)
      , ('JONATHAN', 'J500', 1), ('JONES', 'J500', 1), ('LATAUNYA', 'L350', 1), ('LATONYA', 'L350', 1)
      , ('LATOYA', 'L300', 1), ('LINDA', 'L530', 1), ('LYDIA', 'L310', 1), ('MADDIE', 'M325', 1)
      , ('MADDY', 'M325', 1), ('MADISON', 'M325', 1), ('MALINDA', 'L530', 1), ('MELINDA', 'L530', 1)
      , ('ROBBIE', 'R163', 1), ('ROBERT', 'R163', 1), ('ROBERTS', 'R163', 1), ('TAUNYA', 'L350', 1)
      , ('TERESA', 'T630', 1), ('TERRIE', 'T630', 1), ('TERRY', 'T630', 1), ('TESSA', 'T630', 1)
      , ('THERESA', 'T630', 1), ('TONETTA', 'T530', 1), ('TONI', 'T530', 1), ('TONIA', 'L350', 1)
      , ('TONY', 'A535', 1), ('TONYA', 'L350', 1), ('TOYA', 'L300', 1), ('WILLIAM', 'W450', 1)
      , ('WILLIAMS', 'W450', 1), ('WILLIE', 'W450', 1), ('WILLY', 'W450', 1)
      -- Directions
      , ('EAST', 'E', 0), ('EASTERN', 'E', 0), ('NEST', 'NE', 0), ('NESTERN', 'NE', 0), ('NESTRN', 'NE', 0)
      , ('NO', 'N', 0), ('NORTH', 'N', 0), ('NORTHEAST', 'NE', 0), ('NORTHEASTERN', 'NE', 0)
      , ('NORTHEASTERNS', 'NE', 0), ('NORTHERN', 'N', 0), ('NORTHWEST', 'NW', 0), ('NORTHWESTERN', 'NW', 0)
      , ('NORTHWESTERNS', 'NW', 0), ('NTH', 'N', 0), ('NWST', 'NW', 0), ('NWSTERN', 'NW', 0), ('NWSTRN', 'NW', 0)
      , ('SEST', 'SE', 0), ('SESTERN', 'SE', 0), ('SESTRN', 'SE', 0), ('SO', 'S', 0), ('SOUTH', 'S', 0)
      , ('SOUTHEAST', 'SE', 0), ('SOUTHEASTERN', 'SE', 0), ('SOUTHEASTERNS', 'SE', 0), ('SOUTHERN', 'S', 0)
      , ('SOUTHWEST', 'SW', 0), ('SOUTHWESTERN', 'SW', 0), ('SOUTHWESTERNS', 'SW', 0), ('STH', 'S', 0)
      , ('SWST', 'SW', 0), ('SWSTERN', 'SW', 0), ('SWSTRN', 'SW', 0), ('WESTERN', 'W', 0), ('WST', 'W', 0)
      -- Colors
      , ('BLUE', 'BLU', 0), ('BROWN', 'BRN', 0), ('ORANGE', 'ORG', 0), ('PURPLE', 'PUR', 0), ('WHITE', 'WHT', 0)
      , ('YELLOW', 'YLW', 0)
      -- Common words, A to M
      , ('CEN', 'CTR', 0), ('CENT', 'CTR', 0), ('CENTER', 'CTR', 0), ('CENTERS', 'CTR', 0), ('CENTR', 'CTR', 0)
      , ('CENTRE', 'CTR', 0), ('CHRISTIAN', 'XIAN', 0), ('CHRISTMAS', 'XMAS', 0), ('CNTER', 'CTR', 0)
      , ('CNTR', 'CTR', 0), ('CNTY', 'CTY', 0), ('COUNTY', 'CTY', 0), ('CREEK', 'CRK', 0), ('CRES', 'CRE', 0)
      , ('CRESCENT', 'CRE', 0), ('CRESENT', 'CRE', 0), ('CREST', 'CRE', 0), ('CROSSING', 'CRO', 0)
      , ('CROSSROAD', 'CRO', 0), ('CRSCNT', 'CRS', 0), ('CRSE', 'CRS', 0), ('CRSENT', 'CRS', 0)
      , ('CRSNT', 'CRS', 0), ('CRSSING', 'CRS', 0), ('CRSSNG', 'CRS', 0), ('CSWY', 'CSW', 0), ('CURVE', 'CUR', 0)
      , ('DALE', 'DAL', 0), ('DEPARTMENT', 'DPT', 0), ('DIVIDE', 'DIV', 0), ('DRIV', 'DR', 0), ('DRIVE', 'DR', 0)
      , ('DRIVES', 'DR', 0), ('DRV', 'DR', 0), ('DVD', 'DV', 0), ('ESTATE', 'EST', 0), ('ESTATES', 'EST', 0)
      , ('ESTS', 'EST', 0), ('EXPR', 'EXP', 0), ('EXPRESS', 'EXP', 0), ('EXPRESSWAY', 'EXP', 0), ('EXPW', 'EXP', 0)
      , ('EXPY', 'EXP', 0), ('EXTENSION', 'EXT', 0), ('EXTENSIONS', 'EXT', 0), ('EXTN', 'EXT', 0)
      , ('EXTNSN', 'EXT', 0), ('EXTS', 'EXT', 0), ('FALL', 'FAL', 0), ('FALLS', 'FAL', 0), ('FAMILY', 'FAM', 0)
      , ('FERRY', 'FER', 0), ('FIELD', 'FIE', 0), ('FIELDS', 'FIE', 0), ('FLAT', 'FLA', 0), ('FLATS', 'FLA', 0)
      , ('FLDS', 'FLD', 0), ('FLOOR', 'FLO', 0), ('FLS', 'FLO', 0), ('FLTS', 'FLT', 0), ('FMLY', 'FAM', 0)
      , ('FORD', 'FOR', 0), ('FORDS', 'FOR', 0), ('FOREST', 'FOR', 0), ('FORESTS', 'FOR', 0), ('FORG', 'FOR', 0)
      , ('FORGE', 'FOR', 0), ('FORGES', 'FOR', 0), ('FORK', 'FOR', 0), ('FORKS', 'FOR', 0), ('FORT', 'FOR', 0)
      , ('FREEWAY', 'FRWY', 0), ('FREEWY', 'FRWY', 0), ('FRKS', 'FRK', 0), ('FRONT', 'FRO', 0), ('FRRY', 'FRR', 0)
      , ('FRST', 'FRS', 0), ('FRWAY', 'FRWY', 0), ('FRY', 'FRWY', 0), ('FWY', 'FRWY', 0), ('GARDEN', 'GAR', 0)
      , ('GARDENS', 'GAR', 0), ('GARDN', 'GAR', 0), ('GATEWAY', 'GTWY', 0), ('GATEWY', 'GTWY', 0)
      , ('GATWAY', 'GTWY', 0), ('GDNS', 'GDN', 0), ('GENL', 'GEN', 0), ('GLEN', 'GLE', 0), ('GLENS', 'GLE', 0)
      , ('GLN', 'GLE', 0), ('GRDEN', 'GRD', 0), ('GRDN', 'GRD', 0), ('GRDNS', 'GRD', 0), ('GREEN', 'GRN', 0)
      , ('GREENS', 'GRN', 0), ('GROV', 'GRO', 0), ('GROVE', 'GRO', 0), ('GROVES', 'GRO', 0), ('GRV', 'GRO', 0)
      , ('GTWAY', 'GTWY', 0), ('HANGAR', 'HAN', 0), ('HARB', 'HAR', 0), ('HARBOR', 'HAR', 0), ('HARBORS', 'HAR', 0)
      , ('HARBR', 'HAR', 0), ('HAVEN', 'HAV', 0), ('HAVN', 'HAV', 0), ('HEALTH', 'HEA', 0)
      , ('HEALTHCARE', 'HEA', 0), ('HEIGHT', 'HEI', 0), ('HEIGHTS', 'HEI', 0), ('HGTS', 'HGT', 0)
      , ('HIGHWAY', 'HIWY', 0), ('HIGHWY', 'HIWY', 0), ('HILL', 'HIL', 0), ('HILLS', 'HIL', 0)
      , ('HIWAY', 'HIWY', 0), ('HLLW', 'HL', 0), ('HLS', 'HL', 0), ('HLTHCARE', 'HLT', 0), ('HOLLOW', 'HOL', 0)
      , ('HOLLOWS', 'HOL', 0), ('HOLW', 'HOL', 0), ('HOLWS', 'HOL', 0), ('HOSPITAL', 'HOS', 0)
      , ('HOSPITALS', 'HOS', 0), ('HRBOR', 'HRB', 0), ('HWAY', 'HWY', 0), ('INLET', 'INL', 0), ('INLT', 'INL', 0)
      , ('INSTITUTE', 'INS', 0), ('ISLAND', 'ISL', 0), ('ISLANDS', 'ISL', 0), ('ISLE', 'ISL', 0)
      , ('ISLES', 'ISL', 0), ('ISLND', 'ISL', 0), ('ISLNDS', 'ISL', 0), ('JCTION', 'JCT', 0), ('JCTN', 'JCT', 0)
      , ('JCTNS', 'JCT', 0), ('JCTS', 'JCT', 0), ('JUNCTION', 'JCT', 0), ('JUNCTIONS', 'JCT', 0)
      , ('JUNCTN', 'JCT', 0), ('JUNCTON', 'JCT', 0), ('KEYS', 'KEY', 0), ('KNLS', 'KNL', 0), ('KNOL', 'KNL', 0)
      , ('KNOLL', 'KNL', 0), ('KNOLLS', 'KNL', 0), ('KYS', 'KY', 0), ('LAKE', 'LA', 0), ('LAKES', 'LA', 0)
      , ('LAND', 'LN', 0), ('LANDING', 'LN', 0), ('LANE', 'LN', 0), ('LANES', 'LN', 0), ('LCKS', 'LCK', 0)
      , ('LDGE', 'LDG', 0), ('LIGHT', 'LGT', 0), ('LIGHTS', 'LGT', 0), ('LIVING', 'LVG', 0), ('LNDG', 'LND', 0)
      , ('LNDNG', 'LND', 0), ('LOAF', 'LOA', 0), ('LOBBY', 'LOB', 0), ('LOCK', 'LOC', 0), ('LOCKS', 'LOC', 0)
      , ('LODG', 'LOD', 0), ('LODGE', 'LOD', 0), ('LOOP', 'LOO', 0), ('LOOPS', 'LOO', 0), ('LOWER', 'LOW', 0)
      , ('MALL', 'MAL', 0), ('MANAGEMENT', 'MAN', 0), ('MANAGMENT', 'MAN', 0), ('MANOR', 'MAN', 0)
      , ('MANORS', 'MAN', 0), ('MATERIAL', 'MAT', 0), ('MDWS', 'MDW', 0), ('MEADOW', 'MEA', 0)
      , ('MEADOWS', 'MEA', 0), ('MEDCL', 'MED', 0), ('MEDICAL', 'MED', 0), ('MEDOWS', 'MED', 0), ('MEML', 'MEM', 0)
      , ('MEMORIAL', 'MEM', 0), ('METHODIST', 'MTHD', 0), ('MEWS', 'MEW', 0), ('MGNT', 'MGN', 0)
      , ('MILL', 'MIL', 0), ('MILLS', 'MIL', 0), ('MISSION', 'MIS', 0), ('MISSN', 'MIS', 0), ('MNGT', 'MNG', 0)
      , ('MNRS', 'MNR', 0), ('MNTAIN', 'MNT', 0), ('MNTN', 'MNT', 0), ('MNTNS', 'MNT', 0), ('MOTORWAY', 'MTWY', 0)
      , ('MOUNT', 'MT', 0), ('MOUNTAIN', 'MT', 0), ('MOUNTAINS', 'MT', 0), ('MOUNTIN', 'MT', 0), ('MSSN', 'MSN', 0)
      , ('MTIN', 'MT', 0), ('MTN', 'MT', 0), ('MTRL', 'MTR', 0)
      -- Common words, N to Z
      , ('NECK', 'NEC', 0), ('OFFICE', 'OFF', 0), ('ONCOLOGY', 'ONC', 0), ('ORCH', 'ORC', 0), ('ORCHARD', 'ORC', 0)
      , ('ORCHRD', 'ORC', 0), ('OVAL', 'OVL', 0), ('OVERPASS', 'OVE', 0), ('PARK', 'PK', 0), ('PARKS', 'PK', 0)
      , ('PARKWAY', 'PKWY', 0), ('PARKWAYS', 'PKWY', 0), ('PARKWY', 'PKWY', 0), ('PASS', 'PAS', 0)
      , ('PASSAGE', 'PAS', 0), ('PATH', 'PAT', 0), ('PATHS', 'PAT', 0), ('PENTHOUSE', 'PEN', 0)
      , ('PHARMACY', 'PHA', 0), ('PIER', 'PIE', 0), ('PIKE', 'PIK', 0), ('PIKES', 'PIK', 0), ('PINE', 'PIN', 0)
      , ('PINES', 'PIN', 0), ('PKWAY', 'PKWY', 0), ('PKWYS', 'PKWY', 0), ('PKY', 'PKWY', 0), ('PLACE', 'PLA', 0)
      , ('PLAIN', 'PLA', 0), ('PLAINES', 'PLA', 0), ('PLAINS', 'PLA', 0), ('PLAZA', 'PL', 0), ('PLN', 'PLA', 0)
      , ('PLNS', 'PLA', 0), ('PLZA', 'PLZ', 0), ('PNES', 'PNE', 0), ('POINT', 'PT', 0), ('POINTS', 'PT', 0)
      , ('PORT', 'POR', 0), ('PORTS', 'POR', 0), ('PRAIRIE', 'PRA', 0), ('PRARIE', 'PRA', 0), ('PRTS', 'PRT', 0)
      , ('PTS', 'PT', 0), ('RADIAL', 'RAD', 0), ('RADIEL', 'RAD', 0), ('RADL', 'RAD', 0), ('RAMP', 'RAM', 0)
      , ('RANCH', 'RAN', 0), ('RANCHES', 'RAN', 0), ('RAPID', 'RAP', 0), ('RAPIDS', 'RAP', 0), ('RDGE', 'RDG', 0)
      , ('RDGS', 'RDG', 0), ('REAR', 'REA', 0), ('REGION', 'RGN', 0), ('REGIONAL', 'RGN', 0), ('REGN', 'RGN', 0)
      , ('REST', 'RES', 0), ('RIDGE', 'RID', 0), ('RIDGES', 'RID', 0), ('RIVER', 'RIV', 0), ('RIVR', 'RIV', 0)
      , ('RNCH', 'RNC', 0), ('RNCHS', 'RNC', 0), ('ROAD', 'RD', 0), ('ROADS', 'RD', 0), ('ROOM', 'ROO', 0)
      , ('ROUTE', 'RTE', 0), ('RPDS', 'RPD', 0), ('SAINT', 'ST', 0), ('SAINTS', 'ST', 0), ('SERVICE', 'SVC', 0)
      , ('SERVICES', 'SVC', 0), ('SHLS', 'SHL', 0), ('SHOAL', 'SHL', 0), ('SHOALS', 'SHL', 0), ('SHOAR', 'SHR', 0)
      , ('SHOARS', 'SHR', 0), ('SHORE', 'SHR', 0), ('SHORES', 'SHR', 0), ('SHRS', 'SHR', 0), ('SKYWAY', 'SKWY', 0)
      , ('SLIP', 'SLP', 0), ('SPACE', 'SPC', 0), ('SPGS', 'SPG', 0), ('SPNG', 'SPG', 0), ('SPNGS', 'SPGS', 0)
      , ('SPRING', 'SPG', 0), ('SPRINGS', 'SPGS', 0), ('SPRNG', 'SPG', 0), ('SPRNGS', 'SPGS', 0)
      , ('SPURS', 'SPUR', 0), ('SQR', 'SQ', 0), ('SQRE', 'SQ', 0), ('SQRS', 'SQ', 0), ('SQU', 'SQ', 0)
      , ('SQUARE', 'SQ', 0), ('SQUARES', 'SQ', 0), ('SRV', 'SVC', 0), ('SRVS', 'SVC', 0), ('STATION', 'STA', 0)
      , ('STATN', 'STA', 0), ('STN', 'STA', 0), ('STR', 'ST', 0), ('STRAV', 'STRA', 0), ('STRAVE', 'STRA', 0)
      , ('STRAVEN', 'STRA', 0), ('STRAVENUE', 'STRA', 0), ('STRAVN', 'STRA', 0), ('STREAM', 'STRM', 0)
      , ('STREET', 'ST', 0), ('STREETS', 'STS', 0), ('STREME', 'STRM', 0), ('STRT', 'ST', 0), ('STRVN', 'STRA', 0)
      , ('STRVNUE', 'STRA', 0), ('SUITE', 'STE', 0), ('SUMIT', 'SMT', 0), ('SUMITT', 'SMT', 0)
      , ('SUMMIT', 'SMT', 0), ('SURGERY', 'SURG', 0), ('SURGICAL', 'SURG', 0), ('SVCS', 'SVC', 0)
      , ('SYST', 'SYS', 0), ('SYSTEM', 'SYS', 0), ('SYSTEMS', 'SYS', 0), ('TERR', 'TER', 0), ('TERRACE', 'TER', 0)
      , ('THROUGH', 'TRWY', 0), ('TPK', 'TPKE', 0), ('TR', 'TRL', 0), ('TRACE', 'TRCE', 0), ('TRACES', 'TRCE', 0)
      , ('TRACK', 'TRAK', 0), ('TRACKS', 'TRAK', 0), ('TRAFFICWAY', 'TRFY', 0), ('TRAIL', 'TRL', 0)
      , ('TRAILER', 'TRLR', 0), ('TRAILS', 'TRL', 0), ('TRK', 'TRAK', 0), ('TRKS', 'TRAK', 0), ('TRLS', 'TRL', 0)
      , ('TRNPK', 'TPKE', 0), ('TRPK', 'TPKE', 0), ('TUNEL', 'TUNL', 0), ('TUNLS', 'TUNL', 0)
      , ('TUNNEL', 'TUNL', 0), ('TUNNELS', 'TUNL', 0), ('TUNNL', 'TUNL', 0), ('TURNPIKE', 'TPKE', 0)
      , ('TURNPK', 'TPKE', 0), ('UNDERPASS', 'UPAS', 0), ('UNION', 'UN', 0), ('UNIONS', 'UN', 0)
      , ('UNIVERSITY', 'UNIV', 0), ('UPPER', 'UPPR', 0), ('VALLEY', 'VLY', 0), ('VALLEYS', 'VLY', 0)
      , ('VALLY', 'VLY', 0), ('VDCT', 'VIA', 0), ('VIADCT', 'VIA', 0), ('VIADUCT', 'VIA', 0), ('VIEW', 'VW', 0)
      , ('VIEWS', 'VW', 0), ('VILL', 'VLG', 0), ('VILLAG', 'VLG', 0), ('VILLAGE', 'VLG', 0), ('VILLAGES', 'VLG', 0)
      , ('VILLE', 'VLG', 0), ('VILLG', 'VLG', 0), ('VILLIAGE', 'VLG', 0), ('VIST', 'VIS', 0), ('VISTA', 'VIS', 0)
      , ('VLGS', 'VLG', 0), ('VLLY', 'VLY', 0), ('VST', 'VIS', 0), ('VSTA', 'VIS', 0), ('WALK', 'WK', 0)
      , ('WALKS', 'WK', 0), ('WAREHOUSE', 'WHSE', 0), ('WAYS', 'WAY', 0), ('WELL', 'WL', 0), ('WELLS', 'WL', 0)
      , ('WEST', 'W', 0), ('WLS', 'WL', 0), ('WOMAN', 'WMN', 0), ('WOMANS', 'WMN', 0), ('WOMEN', 'WMN', 0)
      , ('WOMENS', 'WMN', 0), ('WY', 'WAY', 0)
    ) w (word, code, is_first_name)
    WHERE starts_with(remaining_upper, w.word || ' ')
      AND (EntityTypeCode IS NULL OR w.is_first_name = CASE WHEN EntityTypeCode = 'PER' THEN 1 ELSE 0 END)
    ORDER BY length(w.word) DESC, w.is_first_name DESC LIMIT 1;

    -- Not in the list: keep the word as it is.
    IF found_word IS NULL THEN
      found_word := split_part(remaining, ' ', 1);
      found_code := found_word;
    END IF;

    new_text := btrim(concat(new_text, ' ', found_code));
    remaining := ltrim(substr(remaining, length(found_word) + 1));
  END LOOP;
  RETURN left(new_text, 255);
END $$;

-- One code for each word. Null when nothing is left to match on.
CREATE FUNCTION private.ufnc_MatchKey(RawText text, EntityTypeCode text DEFAULT NULL) RETURNS varchar(255)
LANGUAGE plpgsql IMMUTABLE SET search_path = ''
AS $$
DECLARE
  source text := left(RawText, 255);
  comma integer := strpos(concat(source, ','), ',');
  before_comma text := upper(private.ufnc_StripIt(concat(' ', left(source, comma - 1), ' '), true));
  after_comma text := upper(private.ufnc_StripIt(concat(' ', substr(source, comma + 1), ' '), true));
  base_text text;
  word text;
  match_key text := '';
BEGIN
  base_text := CASE
    -- A person: the last name, before the comma, is left as it is.
    WHEN EntityTypeCode = 'PER' THEN concat(before_comma, ' ', private.ufnc_TextAlgorithm(after_comma, 'PER'))
    -- Type not given: first names are looked up only after the comma.
    WHEN EntityTypeCode IS NULL THEN concat(private.ufnc_TextAlgorithm(before_comma, 'ORG'), ' ', private.ufnc_TextAlgorithm(after_comma))
    ELSE private.ufnc_TextAlgorithm(upper(private.ufnc_StripIt(concat(' ', source, ' '), true)), EntityTypeCode)
  END;

  FOREACH word IN ARRAY regexp_split_to_array(btrim(base_text), ' +')
  LOOP
    -- A word that is already a code, such as A524, is kept.
    match_key := concat(match_key, ' ', CASE
      WHEN word = '' THEN NULL
      WHEN word ~ '^[A-Z][0-9]..$' THEN word
      WHEN word LIKE '=%' THEN substr(word, 2)
      ELSE private.adb_soundex(word)
    END);
  END LOOP;
  RETURN nullif(left(btrim(match_key), 255), '');
END $$;

-- IndexName -------------------------------------------------------------------

-- 'The Example Group' -> 'Example Group, The'. An "A" before & or + is an initial, as in 'A & B Plumbing'.
CREATE FUNCTION private.adb_article_last(full_name text) RETURNS text
LANGUAGE sql IMMUTABLE SET search_path = ''
AS $$
  SELECT regexp_replace(btrim(regexp_replace(full_name, '\s+', ' ', 'g')), '^(A|An|The) ([^&+].*)$', '\2, \1', 'i')
$$;

-- 'Last, First Middle Generation', leaving out whatever is empty.
CREATE FUNCTION private.adb_person_index_name(last_name text, first_name text, middle_name text, generation text) RETURNS text
LANGUAGE sql IMMUTABLE SET search_path = ''
AS $$
  SELECT concat_ws(', '
    , nullif(btrim(last_name), '')
    , nullif(concat_ws(' ', nullif(btrim(first_name), ''), nullif(btrim(middle_name), ''), nullif(btrim(generation), '')), ''))
$$;

-- The index name according to the detail tables, or null for a group or a name with no details yet.
CREATE FUNCTION private.adb_index_name(name_id integer) RETURNS text
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = ''
AS $$
  SELECT private.adb_person_index_name(LastName, FirstName, MiddleName, Generation) FROM public.adb_Persons WHERE NameID = name_id
  UNION ALL
  SELECT private.adb_article_last(Org) FROM public.adb_Orgs WHERE NameID = name_id
$$;
REVOKE ALL ON FUNCTION private.adb_index_name(integer) FROM PUBLIC;

-- Once a person or organization has details, IndexName always comes from them, even if someone types over it.
-- MatchKey follows IndexName for every name, groups included. Different names can share a key,
-- so it suggests possible matches; it does not prove them.
CREATE FUNCTION private.adb_set_index_name() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path = ''
AS $$
BEGIN
  NEW.IndexName := coalesce(private.adb_index_name(NEW.NameID), NEW.IndexName);
  NEW.MatchKey := private.ufnc_MatchKey(NEW.IndexName, NEW.EntityTypeCode);
  RETURN NEW;
END $$;

CREATE TRIGGER adb_set_index_name BEFORE INSERT OR UPDATE ON public.adb_NameIndex
  FOR EACH ROW EXECUTE FUNCTION private.adb_set_index_name();

-- Details added without a NameID get a new adb_NameIndex row. The argument is the EntityTypeCode.
CREATE FUNCTION private.adb_add_name() RETURNS trigger
LANGUAGE plpgsql SET search_path = ''
AS $$
BEGIN
  IF NEW.NameID IS NULL THEN
    INSERT INTO public.adb_NameIndex (EntityTypeCode) VALUES (TG_ARGV[0]) RETURNING NameID INTO NEW.NameID;
  END IF;
  RETURN NEW;
END $$;

-- When details are added or changed, refresh the name's row so the trigger above rewrites IndexName.
-- SECURITY DEFINER because executives may add a person but not update adb_NameIndex themselves.
CREATE FUNCTION private.adb_refresh_index_name() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path = ''
AS $$
BEGIN
  UPDATE public.adb_NameIndex SET IndexName = NULL WHERE NameID = NEW.NameID;
  RETURN NULL;
END $$;

CREATE TRIGGER adb_add_name BEFORE INSERT ON public.adb_Persons FOR EACH ROW EXECUTE FUNCTION private.adb_add_name('PER');
CREATE TRIGGER adb_add_name BEFORE INSERT ON public.adb_Orgs FOR EACH ROW EXECUTE FUNCTION private.adb_add_name('ORG');
CREATE TRIGGER adb_refresh_index_name AFTER INSERT OR UPDATE ON public.adb_Persons FOR EACH ROW EXECUTE FUNCTION private.adb_refresh_index_name();
CREATE TRIGGER adb_refresh_index_name AFTER INSERT OR UPDATE ON public.adb_Orgs FOR EACH ROW EXECUTE FUNCTION private.adb_refresh_index_name();

-- Replaced names --------------------------------------------------------------

CREATE FUNCTION private.adb_check_replacement() RETURNS trigger
LANGUAGE plpgsql SET search_path = ''
AS $$
BEGIN
  IF EXISTS (SELECT 1 FROM public.adb_NameIndex WHERE NameID = NEW.AltNameID AND IsDeleted) THEN
    RAISE EXCEPTION 'AltNameID % is itself deleted; use the valid record', NEW.AltNameID USING ERRCODE = 'check_violation';
  END IF;
  RETURN NEW;
END $$;

CREATE TRIGGER adb_check_replacement BEFORE INSERT OR UPDATE OF AltNameID ON public.adb_NameIndex
  FOR EACH ROW WHEN (NEW.AltNameID IS NOT NULL) EXECUTE FUNCTION private.adb_check_replacement();

-- If A was replaced by B, and B is now replaced by C, A must point to C.
CREATE FUNCTION private.adb_pass_on_replacement() RETURNS trigger
LANGUAGE plpgsql SET search_path = ''
AS $$
BEGIN
  UPDATE public.adb_NameIndex SET AltNameID = NEW.AltNameID WHERE AltNameID = NEW.NameID;
  RETURN NULL;
END $$;

CREATE TRIGGER adb_pass_on_replacement AFTER UPDATE OF AltNameID ON public.adb_NameIndex
  FOR EACH ROW WHEN (NEW.AltNameID IS NOT NULL) EXECUTE FUNCTION private.adb_pass_on_replacement();

-- The valid record for each name: itself, or its replacement. Deleted names without one are left out.
CREATE VIEW private.adb_current_names AS
  SELECT n.NameID, n.AccountID, n.IsDeleted, v.NameID AS CurrentNameID
  FROM public.adb_NameIndex n
  JOIN public.adb_NameIndex v
    ON v.NameID = CASE WHEN n.IsDeleted THEN n.AltNameID ELSE n.NameID END AND NOT v.IsDeleted;

-- Feeding Hope ----------------------------------------------------------------

ALTER TABLE public.feeding_hope_submissions
  ADD COLUMN name_id integer REFERENCES public.adb_NameIndex (NameID) ON DELETE SET NULL;
CREATE INDEX ON public.feeding_hope_submissions (name_id);

-- The entry a sign-in owns. When staff replace an entry, its sign-in follows to the valid record,
-- so replacing an entry that has an AccountID gives that person access to the replacement.
CREATE FUNCTION private.adb_account_name_id(account uuid) RETURNS integer
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = ''
AS $$
  SELECT CurrentNameID FROM private.adb_current_names WHERE AccountID = account ORDER BY IsDeleted, NameID LIMIT 1
$$;
REVOKE ALL ON FUNCTION private.adb_account_name_id(uuid) FROM PUBLIC;

-- Finds or creates the person for one form, and returns the NameID.
--   Signed-in client: the client's own entry if the first and last name agree. New contact details are added to it.
--   Anyone else: an entry with the same first and last name and the same phone or email. It is only
--     linked, never changed, because anyone can type someone else's details into the public form.
--   Otherwise: a new entry. A signed-in client's first one becomes their own entry. A client is never
--     given an existing entry just for typing matching details.
CREATE FUNCTION private.adb_name_for_submission(s public.feeding_hope_submissions) RETURNS integer
LANGUAGE plpgsql SECURITY DEFINER SET search_path = ''
AS $$
DECLARE
  own_id integer := private.adb_account_name_id(s.account_id);
  found_id integer;
  phone_digits text := regexp_replace(s.phone, '\D', '', 'g');
BEGIN
  IF s.account_id IS NOT NULL THEN
    SELECT p.NameID INTO found_id FROM public.adb_Persons p
    WHERE p.NameID = own_id
      AND lower(btrim(p.FirstName)) = lower(btrim(s.first_name)) AND lower(btrim(p.LastName)) = lower(btrim(s.last_name));
  ELSE
    SELECT c.CurrentNameID INTO found_id
    FROM public.adb_Persons p JOIN private.adb_current_names c ON c.NameID = p.NameID
    WHERE lower(btrim(p.FirstName)) = lower(btrim(s.first_name)) AND lower(btrim(p.LastName)) = lower(btrim(s.last_name))
      AND (EXISTS (SELECT 1 FROM public.adb_Phones h WHERE h.NameID = p.NameID AND regexp_replace(h.Phone, '\D', '', 'g') = phone_digits)
        OR EXISTS (SELECT 1 FROM public.adb_Emails e WHERE e.NameID = p.NameID AND lower(btrim(e.Email)) = lower(btrim(s.email))))
    ORDER BY c.IsDeleted, c.CurrentNameID LIMIT 1;
    IF found_id IS NOT NULL THEN RETURN found_id; END IF;
  END IF;

  IF found_id IS NULL THEN
    INSERT INTO public.adb_NameIndex (EntityTypeCode, AccountID)
    VALUES ('PER', CASE WHEN own_id IS NULL THEN s.account_id END) RETURNING NameID INTO found_id;
    INSERT INTO public.adb_Persons (NameID, FirstName, MiddleName, LastName)
    VALUES (found_id, btrim(s.first_name), nullif(btrim(s.middle_name), ''), btrim(s.last_name));
  END IF;

  INSERT INTO public.adb_Addresses (NameID, Address1, Address2, City, StateCode, ZipCode)
  SELECT found_id, btrim(s.address_line_1), nullif(btrim(s.address_line_2), ''), btrim(s.city)
    , (SELECT Code FROM public.sys_Codes WHERE CodeType = 'adb.State' AND Code = s.state), s.zip_code
  WHERE NOT EXISTS (SELECT 1 FROM public.adb_Addresses a WHERE a.NameID = found_id
    AND lower(a.Address1) = lower(btrim(s.address_line_1)) AND lower(coalesce(a.Address2, '')) = lower(coalesce(btrim(s.address_line_2), ''))
    AND left(a.ZipCode, 5) = left(s.zip_code, 5));

  INSERT INTO public.adb_Phones (NameID, Phone)
  SELECT found_id, CASE WHEN length(btrim(s.phone)) <= 20 THEN btrim(s.phone) ELSE phone_digits END
  WHERE NOT EXISTS (SELECT 1 FROM public.adb_Phones h WHERE h.NameID = found_id AND regexp_replace(h.Phone, '\D', '', 'g') = phone_digits);

  INSERT INTO public.adb_Emails (NameID, Email)
  SELECT found_id, btrim(s.email)
  WHERE btrim(s.email) <> ''
    AND NOT EXISTS (SELECT 1 FROM public.adb_Emails e WHERE e.NameID = found_id AND lower(btrim(e.Email)) = lower(btrim(s.email)));

  RETURN found_id;
END $$;
REVOKE ALL ON FUNCTION private.adb_name_for_submission(public.feeding_hope_submissions) FROM PUBLIC;

-- A problem in the address book must never lose a family's form: the form is saved with name_id empty.
-- To try those again:
--   UPDATE public.feeding_hope_submissions s SET name_id = private.adb_name_for_submission(s) WHERE name_id IS NULL;
CREATE FUNCTION private.adb_link_submission() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path = ''
AS $$
BEGIN
  NEW.name_id := private.adb_name_for_submission(NEW);
  RETURN NEW;
EXCEPTION WHEN OTHERS THEN
  RAISE WARNING 'Form % saved without an address book entry: %', NEW.id, SQLERRM;
  NEW.name_id := NULL;
  RETURN NEW;
END $$;

CREATE TRIGGER adb_link_submission BEFORE INSERT ON public.feeding_hope_submissions
  FOR EACH ROW EXECUTE FUNCTION private.adb_link_submission();

-- Security --------------------------------------------------------------------

--                 see    add   update  delete
-- administrator   all    yes   all     all
-- assistant       all    yes   all     no
-- reporter        all    no    no      no
-- executive       all    yes   no      no
-- client          own    own   own     no       (their contact details; staff or the form create the entry)
-- not signed in   none   no    no      no

DO $$
DECLARE t text;
BEGIN
  FOREACH t IN ARRAY ARRAY['sys_codes', 'adb_nameindex', 'adb_persons', 'adb_orgs', 'adb_groups', 'adb_grouplists',
    'adb_addresses', 'adb_emails', 'adb_phones', 'adb_websites', 'adb_identifiers', 'adb_milestones']
  LOOP
    EXECUTE format('ALTER TABLE public.%I ENABLE ROW LEVEL SECURITY', t);
    EXECUTE format('REVOKE ALL ON public.%I FROM PUBLIC, anon, authenticated', t);
    EXECUTE format('GRANT SELECT, INSERT, UPDATE, DELETE ON public.%I TO authenticated', t);
    EXECUTE format('CREATE POLICY "Staff see all" ON public.%I FOR SELECT TO authenticated
      USING ((SELECT private.staff_role()) IS NOT NULL)', t);
    EXECUTE format('CREATE POLICY "Everyone but reporters adds" ON public.%I FOR INSERT TO authenticated
      WITH CHECK ((SELECT private.staff_role()) IN (''administrator'', ''assistant'', ''executive''))', t);
    EXECUTE format('CREATE POLICY "Administrators and assistants update" ON public.%I FOR UPDATE TO authenticated
      USING ((SELECT private.staff_role()) IN (''administrator'', ''assistant''))', t);
    EXECUTE format('CREATE POLICY "Administrators delete" ON public.%I FOR DELETE TO authenticated
      USING ((SELECT private.staff_role()) = ''administrator'')', t);
  END LOOP;
END $$;

-- Clients: their own entry only. Not adb_NameIndex changes, which would let them alter
-- IsDeleted or AccountID, and not group membership.
CREATE FUNCTION private.adb_own_name_id() RETURNS integer
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = ''
AS $$
  SELECT CASE WHEN private.staff_role() IS NULL THEN private.adb_account_name_id((SELECT auth.uid())) END
$$;
REVOKE ALL ON FUNCTION private.adb_own_name_id() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION private.adb_own_name_id() TO authenticated;

CREATE POLICY "Signed-in people read the code lists" ON public.sys_Codes FOR SELECT TO authenticated USING (true);
CREATE POLICY "Clients see their own name" ON public.adb_NameIndex FOR SELECT TO authenticated
  USING (NameID = (SELECT private.adb_own_name_id()));
CREATE POLICY "Clients see their own details" ON public.adb_Persons FOR SELECT TO authenticated
  USING (NameID = (SELECT private.adb_own_name_id()));
CREATE POLICY "Clients update their own details" ON public.adb_Persons FOR UPDATE TO authenticated
  USING (NameID = (SELECT private.adb_own_name_id()));

DO $$
DECLARE t text;
BEGIN
  FOREACH t IN ARRAY ARRAY['adb_addresses', 'adb_emails', 'adb_phones', 'adb_websites', 'adb_identifiers', 'adb_milestones']
  LOOP
    EXECUTE format('CREATE POLICY "Clients see their own" ON public.%I FOR SELECT TO authenticated
      USING (NameID = (SELECT private.adb_own_name_id()))', t);
    EXECUTE format('CREATE POLICY "Clients add their own" ON public.%I FOR INSERT TO authenticated
      WITH CHECK (NameID = (SELECT private.adb_own_name_id()))', t);
    EXECUTE format('CREATE POLICY "Clients update their own" ON public.%I FOR UPDATE TO authenticated
      USING (NameID = (SELECT private.adb_own_name_id()))', t);
  END LOOP;
END $$;

-- Deleting the adb_NameIndex row removes a name and everything attached to it. Details cannot be
-- deleted alone, which would leave a name without them. For everyday removal, set IsDeleted.
REVOKE DELETE ON public.adb_Persons, public.adb_Orgs, public.adb_Groups FROM authenticated;
