-- 1. Rimuove eventuali tabelle preesistenti nell'ordine corretto per le chiavi esterne
DROP TABLE IF EXISTS prenotazioni;
DROP TABLE IF EXISTS aule;
DROP TABLE IF EXISTS utenti;

CREATE TABLE utenti (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    pw VARCHAR(255) NOT NULL,
    ruolo VARCHAR(50) NOT NULL DEFAULT 'studente'
);

CREATE TABLE aule (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    capienza INT NOT NULL,
    ubicazione VARCHAR(150) NOT NULL
);

CREATE TABLE prenotazioni (
    id INT AUTO_INCREMENT PRIMARY KEY,
    utente_email VARCHAR(100) NOT NULL,
    aula_id INT NOT NULL,
    data_prenotazione DATE NOT NULL,
    fascia_oraria VARCHAR(50) NOT NULL,
    FOREIGN KEY (aula_id) REFERENCES aule(id) ON DELETE CASCADE
);

INSERT INTO utenti (nome, email, pw, ruolo) VALUES
    ('Marco Verdi', 'marcoverdi@uni.it', 'password123', 'studente'),
    ('Giovanni Rossi', 'giovannirossi@uni.it', 'password345', 'studente');

INSERT INTO aule (nome, capienza, ubicazione) VALUES
    ('Aula Magna Polo Scientifico', 120, 'Piano Terra - Edificio A'),
    ('Aula Studio Informatica 1', 30, 'Primo Piano - Edificio B'),
    ('Sala Lettura Biblioteca Centrale', 50, 'Secondo Piano - Polo Centrale');
    
    select * from prenotazioni;