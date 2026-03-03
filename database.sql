-- ============================================================
-- NyumbaFinder Kenya - Complete Database Schema
-- Run this file once to set up your database
-- MySQL 5.7+ / MariaDB 10.3+
-- ============================================================

CREATE DATABASE IF NOT EXISTS nyumbafinder CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE nyumbafinder;

-- ============================================================
-- COUNTIES TABLE
-- ============================================================
CREATE TABLE IF NOT EXISTS counties (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    emoji VARCHAR(10) DEFAULT '📍',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ============================================================
-- TOWNS TABLE
-- ============================================================
CREATE TABLE IF NOT EXISTS towns (
    id INT AUTO_INCREMENT PRIMARY KEY,
    county_id INT NOT NULL,
    name VARCHAR(150) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (county_id) REFERENCES counties(id) ON DELETE CASCADE
);

-- ============================================================
-- INSTITUTIONS TABLE (Universities, Colleges, KMTC, etc.)
-- ============================================================
CREATE TABLE IF NOT EXISTS institutions (
    id INT AUTO_INCREMENT PRIMARY KEY,
    county_id INT NOT NULL,
    name VARCHAR(200) NOT NULL,
    short_name VARCHAR(50),
    type ENUM('university','college','kmtc','polytechnic','institute','school') DEFAULT 'university',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (county_id) REFERENCES counties(id) ON DELETE CASCADE
);

-- ============================================================
-- RESIDENTIAL AREAS (linked to institutions OR towns)
-- ============================================================
CREATE TABLE IF NOT EXISTS residential_areas (
    id INT AUTO_INCREMENT PRIMARY KEY,
    county_id INT NOT NULL,
    institution_id INT DEFAULT NULL,
    town_id INT DEFAULT NULL,
    name VARCHAR(200) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (county_id) REFERENCES counties(id) ON DELETE CASCADE,
    FOREIGN KEY (institution_id) REFERENCES institutions(id) ON DELETE SET NULL,
    FOREIGN KEY (town_id) REFERENCES towns(id) ON DELETE SET NULL
);

-- ============================================================
-- USERS TABLE (both seekers and owners)
-- ============================================================
CREATE TABLE IF NOT EXISTS users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    email VARCHAR(200) UNIQUE NOT NULL,
    phone VARCHAR(20) NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    role ENUM('seeker','owner','admin') DEFAULT 'seeker',
    county_id INT DEFAULT NULL,
    profile_verified TINYINT(1) DEFAULT 0,
    national_id VARCHAR(20) DEFAULT NULL,
    is_active TINYINT(1) DEFAULT 1,
    reset_token VARCHAR(100) DEFAULT NULL,
    reset_expires DATETIME DEFAULT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (county_id) REFERENCES counties(id) ON DELETE SET NULL
);

-- ============================================================
-- LISTINGS TABLE
-- ============================================================
CREATE TABLE IF NOT EXISTS listings (
    id INT AUTO_INCREMENT PRIMARY KEY,
    owner_id INT NOT NULL,
    county_id INT NOT NULL,
    town_id INT DEFAULT NULL,
    institution_id INT DEFAULT NULL,
    area_id INT DEFAULT NULL,
    title VARCHAR(255) NOT NULL,
    description TEXT,
    room_type ENUM('single_room','bedsitter','self_contained','1_bedroom','2_bedroom','3_bedroom','studio') NOT NULL,
    rent_price DECIMAL(10,2) NOT NULL,
    deposit VARCHAR(100) DEFAULT NULL,
    exact_location VARCHAR(255) DEFAULT NULL,
    status ENUM('vacant','occupied') DEFAULT 'vacant',
    water_supply ENUM('included','pay_per_unit','borehole','tank','none') DEFAULT 'included',
    electricity ENUM('token','included','shared') DEFAULT 'token',
    is_active TINYINT(1) DEFAULT 1,
    is_approved TINYINT(1) DEFAULT 1,
    views INT DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (owner_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (county_id) REFERENCES counties(id),
    FOREIGN KEY (town_id) REFERENCES towns(id) ON DELETE SET NULL,
    FOREIGN KEY (institution_id) REFERENCES institutions(id) ON DELETE SET NULL,
    FOREIGN KEY (area_id) REFERENCES residential_areas(id) ON DELETE SET NULL
);

-- ============================================================
-- LISTING AMENITIES
-- ============================================================
CREATE TABLE IF NOT EXISTS amenities (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE IF NOT EXISTS listing_amenities (
    listing_id INT NOT NULL,
    amenity_id INT NOT NULL,
    PRIMARY KEY (listing_id, amenity_id),
    FOREIGN KEY (listing_id) REFERENCES listings(id) ON DELETE CASCADE,
    FOREIGN KEY (amenity_id) REFERENCES amenities(id) ON DELETE CASCADE
);

-- ============================================================
-- LISTING IMAGES
-- ============================================================
CREATE TABLE IF NOT EXISTS listing_images (
    id INT AUTO_INCREMENT PRIMARY KEY,
    listing_id INT NOT NULL,
    image_path VARCHAR(255) NOT NULL,
    is_primary TINYINT(1) DEFAULT 0,
    uploaded_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (listing_id) REFERENCES listings(id) ON DELETE CASCADE
);

-- ============================================================
-- SAVED LISTINGS (bookmarks by seekers)
-- ============================================================
CREATE TABLE IF NOT EXISTS saved_listings (
    user_id INT NOT NULL,
    listing_id INT NOT NULL,
    saved_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (user_id, listing_id),
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (listing_id) REFERENCES listings(id) ON DELETE CASCADE
);

-- ============================================================
-- CONTACT REQUESTS (when seeker contacts owner)
-- ============================================================
CREATE TABLE IF NOT EXISTS contact_requests (
    id INT AUTO_INCREMENT PRIMARY KEY,
    listing_id INT NOT NULL,
    seeker_name VARCHAR(150) NOT NULL,
    seeker_phone VARCHAR(20) NOT NULL,
    seeker_email VARCHAR(200) DEFAULT NULL,
    message TEXT,
    contacted_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (listing_id) REFERENCES listings(id) ON DELETE CASCADE
);

-- ============================================================
-- SESSIONS TABLE
-- ============================================================
CREATE TABLE IF NOT EXISTS user_sessions (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    token VARCHAR(128) NOT NULL UNIQUE,
    ip_address VARCHAR(45),
    user_agent TEXT,
    expires_at DATETIME NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- ============================================================
-- SEED: AMENITIES
-- ============================================================
INSERT IGNORE INTO amenities (name) VALUES
('WiFi / Internet'),('Parking'),('Furnished'),('CCTV / Security'),('Generator'),
('Watchman / Caretaker'),('Balcony'),('Garden Access'),('Swimming Pool'),('Gym'),
('Solar Water Heating'),('Gated Community'),('Near Market'),('Near Hospital'),
('Near School'),('Near Bus Stage'),('Water Included'),('Electricity Included'),
('Borehole Water'),('24hr Security'),('Tiled Floors'),('Own Bathroom'),
('Own Kitchen'),('Shared Kitchen'),('Shared Bathroom'),('Water Tank');

-- ============================================================
-- SEED: COUNTIES (All 47)
-- ============================================================
INSERT IGNORE INTO counties (name, emoji) VALUES
('Nairobi','🏙'),('Mombasa','🌊'),('Kwale','🐢'),('Kilifi','🌴'),('Tana River','🌊'),
('Lamu','⛵'),('Taita Taveta','🦁'),('Garissa','🌵'),('Wajir','🌵'),('Mandera','🌵'),
('Marsabit','🌵'),('Isiolo','🌵'),('Meru','☕'),('Tharaka Nithi','🌾'),('Embu','🌄'),
('Kitui','🌵'),('Machakos','🏔'),('Makueni','🦒'),('Nyandarua','🌿'),('Nyeri','🌲'),
('Kirinyaga','🏔'),("Murang'a",'☕'),('Kiambu','🌿'),('Turkana','🌅'),('West Pokot','🦅'),
('Samburu','🦒'),('Trans Nzoia','🌻'),('Uasin Gishu','🌾'),('Elgeyo Marakwet','⛰'),
('Nandi','🏃'),('Baringo','🦒'),('Laikipia','🦁'),('Nakuru','🦒'),('Narok','🦓'),
('Kajiado','🦁'),('Kericho','🍵'),('Bomet','🍃'),('Kakamega','🌳'),('Vihiga','☘'),
('Bungoma','🌽'),('Busia','🌊'),('Siaya','🐟'),('Kisumu','🦛'),('Homa Bay','🐟'),
('Migori','🌊'),('Kisii','🍵'),('Nyamira','🌿');

-- ============================================================
-- SEED: TOWNS (major ones per county)
-- ============================================================
-- Nairobi (id=1)
INSERT IGNORE INTO towns (county_id, name) SELECT id, t.name FROM counties c, (
  SELECT 'Nairobi CBD' name UNION SELECT 'Westlands' UNION SELECT 'Kasarani' UNION
  SELECT 'Embakasi' UNION SELECT 'Ruaraka' UNION SELECT 'Langata' UNION
  SELECT 'Makadara' UNION SELECT 'Starehe' UNION SELECT 'Kibra' UNION SELECT 'Dagoretti'
) t WHERE c.name='Nairobi';

-- Mombasa (id=2)
INSERT IGNORE INTO towns (county_id, name) SELECT id, t.name FROM counties c, (
  SELECT 'Mombasa CBD' name UNION SELECT 'Nyali' UNION SELECT 'Likoni' UNION
  SELECT 'Kisauni' UNION SELECT 'Changamwe' UNION SELECT 'Mvita'
) t WHERE c.name='Mombasa';

-- Kisumu
INSERT IGNORE INTO towns (county_id, name) SELECT id, t.name FROM counties c, (
  SELECT 'Kisumu CBD' name UNION SELECT 'Nyalenda' UNION SELECT 'Mamboleo' UNION
  SELECT 'Kondele' UNION SELECT 'Manyatta' UNION SELECT 'Kolwa' UNION SELECT 'Ahero'
) t WHERE c.name='Kisumu';

-- Nakuru
INSERT IGNORE INTO towns (county_id, name) SELECT id, t.name FROM counties c, (
  SELECT 'Nakuru Town' name UNION SELECT 'Naivasha' UNION SELECT 'Gilgil' UNION
  SELECT 'Molo' UNION SELECT 'Subukia' UNION SELECT 'Bahati'
) t WHERE c.name='Nakuru';

-- Uasin Gishu
INSERT IGNORE INTO towns (county_id, name) SELECT id, t.name FROM counties c, (
  SELECT 'Eldoret Town' name UNION SELECT 'Turbo' UNION SELECT 'Moiben' UNION SELECT 'Kapsabet'
) t WHERE c.name='Uasin Gishu';

-- Kiambu
INSERT IGNORE INTO towns (county_id, name) SELECT id, t.name FROM counties c, (
  SELECT 'Thika' name UNION SELECT 'Ruiru' UNION SELECT 'Kiambu Town' UNION
  SELECT 'Limuru' UNION SELECT 'Karuri' UNION SELECT 'Kikuyu' UNION SELECT 'Gatundu' UNION SELECT 'Juja'
) t WHERE c.name='Kiambu';

-- Meru
INSERT IGNORE INTO towns (county_id, name) SELECT id, t.name FROM counties c, (
  SELECT 'Meru Town' name UNION SELECT 'Nkubu' UNION SELECT 'Timau' UNION SELECT 'Maua' UNION SELECT 'Laare'
) t WHERE c.name='Meru';

-- Kitui
INSERT IGNORE INTO towns (county_id, name) SELECT id, t.name FROM counties c, (
  SELECT 'Kitui Town' name UNION SELECT 'Mwingi' UNION SELECT 'Mutomo' UNION SELECT 'Migwani' UNION SELECT 'Zombe'
) t WHERE c.name='Kitui';

-- Machakos
INSERT IGNORE INTO towns (county_id, name) SELECT id, t.name FROM counties c, (
  SELECT 'Machakos Town' name UNION SELECT 'Athi River' UNION SELECT 'Kangundo' UNION
  SELECT 'Matuu' UNION SELECT 'Wote'
) t WHERE c.name='Machakos';

-- Kisii
INSERT IGNORE INTO towns (county_id, name) SELECT id, t.name FROM counties c, (
  SELECT 'Kisii Town' name UNION SELECT 'Suneka' UNION SELECT 'Ogembo' UNION SELECT 'Keroka' UNION SELECT 'Nyamache'
) t WHERE c.name='Kisii';

-- Kakamega
INSERT IGNORE INTO towns (county_id, name) SELECT id, t.name FROM counties c, (
  SELECT 'Kakamega Town' name UNION SELECT 'Mumias' UNION SELECT 'Butere' UNION
  SELECT 'Khayega' UNION SELECT 'Malava'
) t WHERE c.name='Kakamega';

-- Nyeri
INSERT IGNORE INTO towns (county_id, name) SELECT id, t.name FROM counties c, (
  SELECT 'Nyeri Town' name UNION SELECT 'Othaya' UNION SELECT 'Karatina' UNION
  SELECT 'Mukurwe-ini' UNION SELECT 'Naro Moru'
) t WHERE c.name='Nyeri';

-- Embu
INSERT IGNORE INTO towns (county_id, name) SELECT id, t.name FROM counties c, (
  SELECT 'Embu Town' name UNION SELECT 'Runyenjes' UNION SELECT 'Siakago' UNION SELECT 'Manyatta'
) t WHERE c.name='Embu';

-- Laikipia
INSERT IGNORE INTO towns (county_id, name) SELECT id, t.name FROM counties c, (
  SELECT 'Nanyuki' name UNION SELECT 'Rumuruti' UNION SELECT 'Nyahururu' UNION SELECT 'Doldol'
) t WHERE c.name='Laikipia';

-- Trans Nzoia
INSERT IGNORE INTO towns (county_id, name) SELECT id, t.name FROM counties c, (
  SELECT 'Kitale' name UNION SELECT 'Endebess' UNION SELECT 'Kiminini' UNION SELECT 'Saboti'
) t WHERE c.name='Trans Nzoia';

-- ============================================================
-- SEED: INSTITUTIONS
-- ============================================================
-- Nairobi institutions
INSERT IGNORE INTO institutions (county_id, name, short_name, type) SELECT c.id, i.name, i.short_name, i.type FROM counties c, (
  SELECT 'University of Nairobi' name, 'UoN' short_name, 'university' type
  UNION SELECT 'Kenyatta University','KU','university'
  UNION SELECT 'Strathmore University','Strath','university'
  UNION SELECT 'Daystar University','Daystar','university'
  UNION SELECT 'Multimedia University of Kenya','MMU','university'
  UNION SELECT 'Kenya Medical Training College Nairobi','KMTC Nrb','kmtc'
  UNION SELECT 'Kenya Institute of Management','KIM','institute'
  UNION SELECT 'Kenya Utalii College','Utalii','college'
) i WHERE c.name='Nairobi';

-- Mombasa
INSERT IGNORE INTO institutions (county_id, name, short_name, type) SELECT c.id, i.name, i.short_name, i.type FROM counties c, (
  SELECT 'Technical University of Mombasa' name,'TUM' short_name,'university' type
  UNION SELECT 'Kenya Medical Training College Mombasa','KMTC Msa','kmtc'
) i WHERE c.name='Mombasa';

-- Kilifi
INSERT IGNORE INTO institutions (county_id, name, short_name, type) SELECT c.id, i.name, i.short_name, i.type FROM counties c, (
  SELECT 'Pwani University' name,'Pwani' short_name,'university' type
) i WHERE c.name='Kilifi';

-- Kisumu
INSERT IGNORE INTO institutions (county_id, name, short_name, type) SELECT c.id, i.name, i.short_name, i.type FROM counties c, (
  SELECT 'Maseno University' name,'Maseno' short_name,'university' type
  UNION SELECT 'Kisumu National Polytechnic','KNP','polytechnic'
  UNION SELECT 'Kenya Medical Training College Kisumu','KMTC Ksm','kmtc'
) i WHERE c.name='Kisumu';

-- Siaya
INSERT IGNORE INTO institutions (county_id, name, short_name, type) SELECT c.id, i.name, i.short_name, i.type FROM counties c, (
  SELECT 'Jaramogi Oginga Odinga University' name,'JOOUST' short_name,'university' type
) i WHERE c.name='Siaya';

-- Nakuru
INSERT IGNORE INTO institutions (county_id, name, short_name, type) SELECT c.id, i.name, i.short_name, i.type FROM counties c, (
  SELECT 'Egerton University' name,'Egerton' short_name,'university' type
  UNION SELECT 'Kabarak University','Kabarak','university'
  UNION SELECT 'Kenya Medical Training College Nakuru','KMTC Nak','kmtc'
) i WHERE c.name='Nakuru';

-- Uasin Gishu
INSERT IGNORE INTO institutions (county_id, name, short_name, type) SELECT c.id, i.name, i.short_name, i.type FROM counties c, (
  SELECT 'University of Eldoret' name,'UoE' short_name,'university' type
  UNION SELECT 'Moi University','MU','university'
  UNION SELECT 'Kenya Medical Training College Eldoret','KMTC Eld','kmtc'
) i WHERE c.name='Uasin Gishu';

-- Meru
INSERT IGNORE INTO institutions (county_id, name, short_name, type) SELECT c.id, i.name, i.short_name, i.type FROM counties c, (
  SELECT 'Meru University of Science and Technology' name,'MUST' short_name,'university' type
  UNION SELECT 'Mount Kenya University Meru','MKU Meru','university'
  UNION SELECT 'Kenya Medical Training College Meru','KMTC Meru','kmtc'
) i WHERE c.name='Meru';

-- Kiambu
INSERT IGNORE INTO institutions (county_id, name, short_name, type) SELECT c.id, i.name, i.short_name, i.type FROM counties c, (
  SELECT 'Jomo Kenyatta University of Agriculture and Technology' name,'JKUAT' short_name,'university' type
  UNION SELECT 'Mount Kenya University Thika','MKU Thika','university'
  UNION SELECT 'Kenya Medical Training College Thika','KMTC Thika','kmtc'
) i WHERE c.name='Kiambu';

-- Kitui
INSERT IGNORE INTO institutions (county_id, name, short_name, type) SELECT c.id, i.name, i.short_name, i.type FROM counties c, (
  SELECT 'South Eastern Kenya University' name,'SEKU' short_name,'university' type
  UNION SELECT 'Kenya Medical Training College Kitui','KMTC Kitui','kmtc'
) i WHERE c.name='Kitui';

-- Machakos
INSERT IGNORE INTO institutions (county_id, name, short_name, type) SELECT c.id, i.name, i.short_name, i.type FROM counties c, (
  SELECT 'Machakos University' name,'MU Machakos' short_name,'university' type
  UNION SELECT 'Kenya Medical Training College Machakos','KMTC Machakos','kmtc'
) i WHERE c.name='Machakos';

-- Kisii
INSERT IGNORE INTO institutions (county_id, name, short_name, type) SELECT c.id, i.name, i.short_name, i.type FROM counties c, (
  SELECT 'Kisii University' name,'KSU' short_name,'university' type
  UNION SELECT 'Gusii Institute of Technology','GIT','institute'
  UNION SELECT 'Kenya Medical Training College Kisii','KMTC Kisii','kmtc'
) i WHERE c.name='Kisii';

-- Kakamega
INSERT IGNORE INTO institutions (county_id, name, short_name, type) SELECT c.id, i.name, i.short_name, i.type FROM counties c, (
  SELECT 'Masinde Muliro University of Science and Technology' name,'MMUST' short_name,'university' type
  UNION SELECT 'Kenya Medical Training College Kakamega','KMTC Kak','kmtc'
) i WHERE c.name='Kakamega';

-- Embu
INSERT IGNORE INTO institutions (county_id, name, short_name, type) SELECT c.id, i.name, i.short_name, i.type FROM counties c, (
  SELECT 'Embu University' name,'EmbU' short_name,'university' type
  UNION SELECT 'Kenya Medical Training College Embu','KMTC Embu','kmtc'
) i WHERE c.name='Embu';

-- Laikipia
INSERT IGNORE INTO institutions (county_id, name, short_name, type) SELECT c.id, i.name, i.short_name, i.type FROM counties c, (
  SELECT 'Laikipia University' name,'LU' short_name,'university' type
  UNION SELECT 'Dedan Kimathi University of Technology','DeKUT','university'
) i WHERE c.name='Laikipia';

-- Nyeri
INSERT IGNORE INTO institutions (county_id, name, short_name, type) SELECT c.id, i.name, i.short_name, i.type FROM counties c, (
  SELECT 'Kenya Medical Training College Nyeri' name,'KMTC Nyeri' short_name,'kmtc' type
) i WHERE c.name='Nyeri';

-- Tharaka Nithi
INSERT IGNORE INTO institutions (county_id, name, short_name, type) SELECT c.id, i.name, i.short_name, i.type FROM counties c, (
  SELECT 'Chuka University' name,'ChuU' short_name,'university' type
) i WHERE c.name='Tharaka Nithi';

-- Trans Nzoia
INSERT IGNORE INTO institutions (county_id, name, short_name, type) SELECT c.id, i.name, i.short_name, i.type FROM counties c, (
  SELECT 'University of Trans Nzoia' name,'UTN' short_name,'university' type
) i WHERE c.name='Trans Nzoia';

-- Garissa
INSERT IGNORE INTO institutions (county_id, name, short_name, type) SELECT c.id, i.name, i.short_name, i.type FROM counties c, (
  SELECT 'Garissa University' name,'GarU' short_name,'university' type
) i WHERE c.name='Garissa';

-- Homa Bay
INSERT IGNORE INTO institutions (county_id, name, short_name, type) SELECT c.id, i.name, i.short_name, i.type FROM counties c, (
  SELECT 'Tom Mboya University' name,'TMU' short_name,'university' type
) i WHERE c.name='Homa Bay';

-- Migori
INSERT IGNORE INTO institutions (county_id, name, short_name, type) SELECT c.id, i.name, i.short_name, i.type FROM counties c, (
  SELECT 'Rongo University' name,'RU' short_name,'university' type
) i WHERE c.name='Migori';

-- Kirinyaga
INSERT IGNORE INTO institutions (county_id, name, short_name, type) SELECT c.id, i.name, i.short_name, i.type FROM counties c, (
  SELECT 'Kirinyaga University' name,'KyU' short_name,'university' type
) i WHERE c.name='Kirinyaga';

-- Murang'a
INSERT IGNORE INTO institutions (county_id, name, short_name, type) SELECT c.id, i.name, i.short_name, i.type FROM counties c, (
  SELECT "Murang'a University of Technology" name,'MUT' short_name,'university' type
) i WHERE c.name="Murang'a";

-- ============================================================
-- SEED: RESIDENTIAL AREAS (Near Institutions)
-- ============================================================
-- UoN (Nairobi)
INSERT IGNORE INTO residential_areas (county_id, institution_id, name)
SELECT co.id, i.id, a.name FROM counties co
JOIN institutions i ON i.county_id=co.id AND i.short_name='UoN'
JOIN (SELECT 'Ngara' name UNION SELECT 'Smokin Zone' UNION SELECT 'Pumwani' UNION SELECT 'Pangani' UNION SELECT 'Parklands' UNION SELECT 'Roysambu' UNION SELECT 'Githurai 44') a
WHERE co.name='Nairobi';

-- KU (Nairobi)
INSERT IGNORE INTO residential_areas (county_id, institution_id, name)
SELECT co.id, i.id, a.name FROM counties co
JOIN institutions i ON i.county_id=co.id AND i.short_name='KU'
JOIN (SELECT 'Kahawa West' name UNION SELECT 'Kahawa Wendani' UNION SELECT 'Kasarani' UNION SELECT 'Mirema' UNION SELECT 'Thika Road') a
WHERE co.name='Nairobi';

-- JKUAT (Kiambu)
INSERT IGNORE INTO residential_areas (county_id, institution_id, name)
SELECT co.id, i.id, a.name FROM counties co
JOIN institutions i ON i.county_id=co.id AND i.short_name='JKUAT'
JOIN (SELECT 'Juja Town' name UNION SELECT 'Gachororo' UNION SELECT 'Mangu' UNION SELECT 'Witeithie' UNION SELECT 'Kimbo' UNION SELECT 'Juja Farm') a
WHERE co.name='Kiambu';

-- TUM (Mombasa)
INSERT IGNORE INTO residential_areas (county_id, institution_id, name)
SELECT co.id, i.id, a.name FROM counties co
JOIN institutions i ON i.county_id=co.id AND i.short_name='TUM'
JOIN (SELECT 'Mkomani' name UNION SELECT 'Mwembe Tayari' UNION SELECT 'Tudor' UNION SELECT 'Bamburi' UNION SELECT 'Shanzu') a
WHERE co.name='Mombasa';

-- Maseno University (Kisumu)
INSERT IGNORE INTO residential_areas (county_id, institution_id, name)
SELECT co.id, i.id, a.name FROM counties co
JOIN institutions i ON i.county_id=co.id AND i.short_name='Maseno'
JOIN (SELECT 'Maseno Town' name UNION SELECT 'Luanda' UNION SELECT 'Kombewa' UNION SELECT 'Nyawita' UNION SELECT 'Kisian' UNION SELECT 'Ahero') a
WHERE co.name='Kisumu';

-- JOOUST (Siaya)
INSERT IGNORE INTO residential_areas (county_id, institution_id, name)
SELECT co.id, i.id, a.name FROM counties co
JOIN institutions i ON i.county_id=co.id AND i.short_name='JOOUST'
JOIN (SELECT 'Bondo Town' name UNION SELECT 'Naya' UNION SELECT 'Kochogo' UNION SELECT 'Usenge' UNION SELECT 'Yala River') a
WHERE co.name='Siaya';

-- Egerton (Nakuru)
INSERT IGNORE INTO residential_areas (county_id, institution_id, name)
SELECT co.id, i.id, a.name FROM counties co
JOIN institutions i ON i.county_id=co.id AND i.short_name='Egerton'
JOIN (SELECT 'Njoro Town' name UNION SELECT 'Elementaita' UNION SELECT 'Mau Narok' UNION SELECT 'Kamara' UNION SELECT 'Rongai') a
WHERE co.name='Nakuru';

-- Kabarak (Nakuru)
INSERT IGNORE INTO residential_areas (county_id, institution_id, name)
SELECT co.id, i.id, a.name FROM counties co
JOIN institutions i ON i.county_id=co.id AND i.short_name='Kabarak'
JOIN (SELECT 'Free Area' name UNION SELECT 'Kabarak Gate' UNION SELECT 'Marigat Road' UNION SELECT 'Solai') a
WHERE co.name='Nakuru';

-- UoE (Uasin Gishu)
INSERT IGNORE INTO residential_areas (county_id, institution_id, name)
SELECT co.id, i.id, a.name FROM counties co
JOIN institutions i ON i.county_id=co.id AND i.short_name='UoE'
JOIN (SELECT 'Eldoret Town' name UNION SELECT 'Pioneer' UNION SELECT 'Huruma' UNION SELECT 'Kapsabet Road' UNION SELECT 'Kimumu') a
WHERE co.name='Uasin Gishu';

-- Moi University (Uasin Gishu)
INSERT IGNORE INTO residential_areas (county_id, institution_id, name)
SELECT co.id, i.id, a.name FROM counties co
JOIN institutions i ON i.county_id=co.id AND i.short_name='MU'
JOIN (SELECT 'Kesses' name UNION SELECT 'Pioneer' UNION SELECT 'Flats' UNION SELECT 'Sugoi' UNION SELECT 'Elgon View' UNION SELECT 'Langas') a
WHERE co.name='Uasin Gishu';

-- SEKU (Kitui)
INSERT IGNORE INTO residential_areas (county_id, institution_id, name)
SELECT co.id, i.id, a.name FROM counties co
JOIN institutions i ON i.county_id=co.id AND i.short_name='SEKU'
JOIN (SELECT 'Kitui Town' name UNION SELECT 'Mulundi' UNION SELECT 'Miambani' UNION SELECT 'Nzuuni' UNION SELECT 'Kitui CBD' UNION SELECT 'Tseikuru' UNION SELECT 'Endau Road' UNION SELECT 'Katongwe') a
WHERE co.name='Kitui';

-- MUST (Meru)
INSERT IGNORE INTO residential_areas (county_id, institution_id, name)
SELECT co.id, i.id, a.name FROM counties co
JOIN institutions i ON i.county_id=co.id AND i.short_name='MUST'
JOIN (SELECT 'Igoji' name UNION SELECT 'Nkubu' UNION SELECT 'Kathera' UNION SELECT 'Kiirua' UNION SELECT 'Timau Road' UNION SELECT 'Mujwa') a
WHERE co.name='Meru';

-- MMUST (Kakamega)
INSERT IGNORE INTO residential_areas (county_id, institution_id, name)
SELECT co.id, i.id, a.name FROM counties co
JOIN institutions i ON i.county_id=co.id AND i.short_name='MMUST'
JOIN (SELECT 'Kakamega CBD' name UNION SELECT 'Lubao' UNION SELECT 'Lurambi' UNION SELECT 'Amalemba' UNION SELECT 'Shianda' UNION SELECT 'Navakholo') a
WHERE co.name='Kakamega';

-- Kisii University
INSERT IGNORE INTO residential_areas (county_id, institution_id, name)
SELECT co.id, i.id, a.name FROM counties co
JOIN institutions i ON i.county_id=co.id AND i.short_name='KSU'
JOIN (SELECT 'Kisii Town' name UNION SELECT 'Suneka' UNION SELECT 'Boochi' UNION SELECT 'Nyanchwa' UNION SELECT 'Daraja Mbili' UNION SELECT 'Jogoo' UNION SELECT 'Nyabioto') a
WHERE co.name='Kisii';

-- Pwani University (Kilifi)
INSERT IGNORE INTO residential_areas (county_id, institution_id, name)
SELECT co.id, i.id, a.name FROM counties co
JOIN institutions i ON i.county_id=co.id AND i.short_name='Pwani'
JOIN (SELECT 'Kilifi Town' name UNION SELECT 'Bofa' UNION SELECT 'Chasimba' UNION SELECT 'Matsangoni' UNION SELECT 'Junju') a
WHERE co.name='Kilifi';

-- EmbU (Embu)
INSERT IGNORE INTO residential_areas (county_id, institution_id, name)
SELECT co.id, i.id, a.name FROM counties co
JOIN institutions i ON i.county_id=co.id AND i.short_name='EmbU'
JOIN (SELECT 'Embu Town' name UNION SELECT 'Kyeni' UNION SELECT 'Gaturi' UNION SELECT 'Kavutiri' UNION SELECT 'Kianjokoma') a
WHERE co.name='Embu';

-- Machakos University
INSERT IGNORE INTO residential_areas (county_id, institution_id, name)
SELECT co.id, i.id, a.name FROM counties co
JOIN institutions i ON i.county_id=co.id AND i.short_name='MU Machakos'
JOIN (SELECT 'Machakos Town' name UNION SELECT 'Muvuti' UNION SELECT 'Kalama' UNION SELECT 'Kiima Kimwe' UNION SELECT 'Mumbuni') a
WHERE co.name='Machakos';

-- Chuka University
INSERT IGNORE INTO residential_areas (county_id, institution_id, name)
SELECT co.id, i.id, a.name FROM counties co
JOIN institutions i ON i.county_id=co.id AND i.short_name='ChuU'
JOIN (SELECT 'Chuka Town' name UNION SELECT 'Mitunguu' UNION SELECT 'Karingani' UNION SELECT 'Muthambi') a
WHERE co.name='Tharaka Nithi';

-- Laikipia University
INSERT IGNORE INTO residential_areas (county_id, institution_id, name)
SELECT co.id, i.id, a.name FROM counties co
JOIN institutions i ON i.county_id=co.id AND i.short_name='LU'
JOIN (SELECT 'Nyahururu' name UNION SELECT 'Rumuruti Road' UNION SELECT 'Kihingo' UNION SELECT 'Matasia') a
WHERE co.name='Laikipia';

-- DeKUT (Laikipia)
INSERT IGNORE INTO residential_areas (county_id, institution_id, name)
SELECT co.id, i.id, a.name FROM counties co
JOIN institutions i ON i.county_id=co.id AND i.short_name='DeKUT'
JOIN (SELECT 'Nanyuki Town' name UNION SELECT 'Kangaita' UNION SELECT 'Kamwenja' UNION SELECT 'Mwiyogo') a
WHERE co.name='Laikipia';

-- Rongo University (Migori)
INSERT IGNORE INTO residential_areas (county_id, institution_id, name)
SELECT co.id, i.id, a.name FROM counties co
JOIN institutions i ON i.county_id=co.id AND i.short_name='RU'
JOIN (SELECT 'Rongo Town' name UNION SELECT 'Kola' UNION SELECT 'Nyamome' UNION SELECT 'Mwanda' UNION SELECT 'Osiri') a
WHERE co.name='Migori';

-- Garissa University
INSERT IGNORE INTO residential_areas (county_id, institution_id, name)
SELECT co.id, i.id, a.name FROM counties co
JOIN institutions i ON i.county_id=co.id AND i.short_name='GarU'
JOIN (SELECT 'Garissa CBD' name UNION SELECT 'Iftin' UNION SELECT 'Township' UNION SELECT 'Galbet') a
WHERE co.name='Garissa';

-- Tom Mboya University (Homa Bay)
INSERT IGNORE INTO residential_areas (county_id, institution_id, name)
SELECT co.id, i.id, a.name FROM counties co
JOIN institutions i ON i.county_id=co.id AND i.short_name='TMU'
JOIN (SELECT 'Mbita' name UNION SELECT 'Sindo' UNION SELECT 'Rusinga Island' UNION SELECT 'Lwanda Kotieno') a
WHERE co.name='Homa Bay';

-- Kirinyaga University
INSERT IGNORE INTO residential_areas (county_id, institution_id, name)
SELECT co.id, i.id, a.name FROM counties co
JOIN institutions i ON i.county_id=co.id AND i.short_name='KyU'
JOIN (SELECT 'Kerugoya' name UNION SELECT 'Kutus' UNION SELECT 'Sagana' UNION SELECT 'Gitimbi' UNION SELECT 'Gaturi') a
WHERE co.name='Kirinyaga';

-- Admin user (password: Admin@1234)
INSERT IGNORE INTO users (first_name, last_name, email, phone, password_hash, role, profile_verified)
VALUES ('Admin','NyumbaFinder','admin@nyumbafinder.co.ke','0700000000',
'$2y$12$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uAannC', 'admin', 1);

SELECT 'Database setup complete! NyumbaFinder Kenya is ready.' AS status;

-- ============================================================
-- APPLICATIONS TABLE (v2 new feature)
-- ============================================================
CREATE TABLE IF NOT EXISTS applications (
    id INT AUTO_INCREMENT PRIMARY KEY,
    listing_id INT NOT NULL,
    user_id INT DEFAULT NULL,
    applicant_name VARCHAR(200) NOT NULL,
    applicant_phone VARCHAR(30) NOT NULL,
    applicant_email VARCHAR(200) DEFAULT NULL,
    message TEXT,
    move_in_date DATE DEFAULT NULL,
    occupants INT DEFAULT 1,
    status ENUM('pending','approved','rejected','withdrawn') DEFAULT 'pending',
    owner_notes TEXT DEFAULT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (listing_id) REFERENCES listings(id) ON DELETE CASCADE
);

-- Add is_read to contact_requests if missing
ALTER TABLE contact_requests ADD COLUMN IF NOT EXISTS is_read TINYINT(1) DEFAULT 0;

SELECT 'NyumbaFinder Kenya v2 — Database ready!' AS status;
