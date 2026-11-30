-- =====================================================================
-- EcoRastreio | 00 - Criação do banco de dados
-- Execute conectado ao banco "postgres" (ex.: no pgAdmin ou psql).
-- Depois, conecte-se ao banco ecorastreio e rode os scripts 01 a 08.
-- =====================================================================

-- Se quiser recriar do zero, descomente a linha abaixo:
-- DROP DATABASE IF EXISTS ecorastreio;

CREATE DATABASE ecorastreio
    WITH ENCODING = 'UTF8'
    TEMPLATE = template0;

COMMENT ON DATABASE ecorastreio IS
    'EcoRastreio - Sistema de gestão de reciclagem (A3 Banco de Dados)';
