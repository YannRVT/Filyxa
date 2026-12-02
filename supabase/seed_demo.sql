-- Jeu de données de démonstration complet (appliqué après seed.sql par `supabase db reset`).
-- Ne jamais utiliser en production. Toutes les dates sont relatives au jour du reset.
--
-- Comptes supplémentaires (mot de passe Filyxa2027) :
--   thomas@filyxa.local  → Éditeur de « Atelier Démo » (offre Pilote = Pro)
--   paul@filyxa.local    → Admin de « Maison Verdier » (offre Essentiel, sans Pro ; quota de scans épuisé ; interface en anglais)
--   volume@filyxa.local  → Admin de « Atelier Volume » (1 500 matières, 80 modèles : test de charge)
--   giulia@filyxa.local  → Admin de « Lanificio Biella » (fournisseur, disponibilité exacte ; interface en italien)
--   joao@filyxa.local    → Admin de « Têxteis do Porto » (fournisseur, disponibilité masquée, 300 références ; portugais)
--
-- Liens publics : /s/demo-matiere, /s/demo-modele (anglais), /s/demo-collection (italien),
--                 /s/demo-expire (expiré), /s/demo-revoque (révoqué), /s/inconnu (introuvable).

-- Comptes -----------------------------------------------------------------------------------------

with demo (id, email) as (
  values
    ('d0000000-0000-0000-0000-000000000005'::uuid, 'thomas@filyxa.local'),
    ('d0000000-0000-0000-0000-000000000006'::uuid, 'paul@filyxa.local'),
    ('d0000000-0000-0000-0000-000000000007'::uuid, 'giulia@filyxa.local'),
    ('d0000000-0000-0000-0000-000000000008'::uuid, 'joao@filyxa.local'),
    ('d0000000-0000-0000-0000-000000000009'::uuid, 'volume@filyxa.local')
)
insert into auth.users (
  instance_id, id, aud, role, email, encrypted_password, email_confirmed_at,
  raw_app_meta_data, raw_user_meta_data, created_at, updated_at,
  confirmation_token, recovery_token, email_change_token_new, email_change,
  email_change_token_current, phone_change, phone_change_token, reauthentication_token
)
select '00000000-0000-0000-0000-000000000000', id, 'authenticated', 'authenticated',
  email, extensions.crypt('Filyxa2027', extensions.gen_salt('bf')), now(),
  '{"provider":"email","providers":["email"]}', '{}', now(), now(), '', '', '', '', '', '', '', ''
from demo;

insert into auth.identities (id, user_id, provider_id, provider, identity_data, created_at, updated_at, last_sign_in_at)
select gen_random_uuid(), u.id, u.id::text, 'email',
  jsonb_build_object('sub', u.id::text, 'email', u.email, 'email_verified', true), now(), now(), now()
from auth.users u
where u.id in (
  'd0000000-0000-0000-0000-000000000005', 'd0000000-0000-0000-0000-000000000006',
  'd0000000-0000-0000-0000-000000000007', 'd0000000-0000-0000-0000-000000000008',
  'd0000000-0000-0000-0000-000000000009'
);

update public.profiles p set full_name = v.name, locale = v.locale
from (values
  ('d0000000-0000-0000-0000-000000000005'::uuid, 'Thomas Petit', 'fr'),
  ('d0000000-0000-0000-0000-000000000006'::uuid, 'Paul Verdier', 'en'),
  ('d0000000-0000-0000-0000-000000000007'::uuid, 'Giulia Bianchi', 'it'),
  ('d0000000-0000-0000-0000-000000000008'::uuid, 'João Ferreira', 'pt'),
  ('d0000000-0000-0000-0000-000000000009'::uuid, 'Compte Volume', 'fr')
) v (id, name, locale)
where p.id = v.id;

-- Organisations -----------------------------------------------------------------------------------

insert into public.organizations (id, name, kind, plan, scan_quota, created_at) values
  ('d1000000-0000-0000-0000-000000000003', 'Lanificio Biella', 'supplier', 'pilot', 300, now() - interval '70 days'),
  ('d1000000-0000-0000-0000-000000000004', 'Têxteis do Porto', 'supplier', 'pilot', 300, now() - interval '50 days'),
  ('d1000000-0000-0000-0000-000000000005', 'Maison Verdier', 'atelier', 'essential', 1000, now() - interval '40 days'),
  ('d1000000-0000-0000-0000-000000000006', 'Atelier Volume', 'atelier', 'pro', 3000, now() - interval '20 days');

update public.organizations set min_coefficient = 2.8 where id = 'd1000000-0000-0000-0000-000000000001';

insert into public.memberships (user_id, org_id, role) values
  ('d0000000-0000-0000-0000-000000000005', 'd1000000-0000-0000-0000-000000000001', 'editor'),
  ('d0000000-0000-0000-0000-000000000006', 'd1000000-0000-0000-0000-000000000005', 'admin'),
  ('d0000000-0000-0000-0000-000000000007', 'd1000000-0000-0000-0000-000000000003', 'admin'),
  ('d0000000-0000-0000-0000-000000000008', 'd1000000-0000-0000-0000-000000000004', 'admin'),
  ('d0000000-0000-0000-0000-000000000009', 'd1000000-0000-0000-0000-000000000006', 'admin');

-- Invitations : en attente, expirée, révoquée, acceptée.
insert into public.invitations (org_id, email, role, invited_by, created_at, expires_at, accepted_at, revoked_at) values
  ('d1000000-0000-0000-0000-000000000001', 'nina@filyxa.local', 'editor', 'd0000000-0000-0000-0000-000000000002',
   now() - interval '12 hours', now() + interval '36 hours', null, null),
  ('d1000000-0000-0000-0000-000000000001', 'hugo@filyxa.local', 'viewer', 'd0000000-0000-0000-0000-000000000002',
   now() - interval '5 days', now() - interval '3 days', null, null),
  ('d1000000-0000-0000-0000-000000000001', 'sam@filyxa.local', 'editor', 'd0000000-0000-0000-0000-000000000002',
   now() - interval '9 days', now() - interval '7 days', null, now() - interval '8 days'),
  ('d1000000-0000-0000-0000-000000000001', 'thomas@filyxa.local', 'editor', 'd0000000-0000-0000-0000-000000000002',
   now() - interval '30 days', now() - interval '28 days', now() - interval '29 days', null),
  ('d1000000-0000-0000-0000-000000000002', 'luca@filyxa.local', 'viewer', 'd0000000-0000-0000-0000-000000000004',
   now() - interval '2 hours', now() + interval '46 hours', null, null);

-- Fournisseurs : réglages et catalogues -----------------------------------------------------------

insert into public.supplier_settings (org_id, availability_mode, low_stock_threshold_m) values
  ('d1000000-0000-0000-0000-000000000003', 'exact', 100),
  ('d1000000-0000-0000-0000-000000000004', 'hidden', 50);

-- Tissage Démo (paliers, seuil 50 m) : tous les statuts de disponibilité, réglages propres, référence à retirer.
insert into public.supplier_references
  (id, supplier_org_id, code, name, color_name, color_hex, composition, weight_gsm, width_cm, weave, care,
   certifications, uses, stock_m, lead_time_weeks, availability_mode, low_stock_threshold_m, created_at)
values
  ('d3000000-0000-0000-0000-000000000101', 'd1000000-0000-0000-0000-000000000002', 'TD-SRG-280-NO', 'Sergé laine froide', 'Noir', '#1C1C1E',
   '[{"fiber":"WO","pct":62},{"fiber":"PES","pct":38}]', 280, 150, 'twill', '{wash_30,no_bleach,no_tumble,iron_low,dryclean_p}', '{RWS}', '{jacket,trousers}', 210, 4, null, null, now() - interval '60 days'),
  ('d3000000-0000-0000-0000-000000000102', 'd1000000-0000-0000-0000-000000000002', 'TD-GAB-245', 'Gabardine coton stretch', 'Camel', '#B9A58B',
   '[{"fiber":"CO","pct":97},{"fiber":"EL","pct":3}]', 245, 148, 'twill', '{wash_40,no_bleach,tumble_low,iron_medium}', '{GOTS}', '{trousers,coat,jacket}', 180, 3, null, null, now() - interval '58 days'),
  ('d3000000-0000-0000-0000-000000000103', 'd1000000-0000-0000-0000-000000000002', 'TD-CRP-140', 'Crêpe viscose', 'Écru', '#EDE6D6',
   '[{"fiber":"CV","pct":100}]', 140, 140, 'crepe', '{hand_wash,no_bleach,no_tumble,iron_low}', '{}', '{dress,shirt,skirt}', 95, 5, null, null, now() - interval '55 days'),
  ('d3000000-0000-0000-0000-000000000104', 'd1000000-0000-0000-0000-000000000002', 'TD-JRS-180', 'Jersey coton bio', 'Gris chiné', '#9A9A9C',
   '[{"fiber":"CO","pct":95},{"fiber":"EL","pct":5}]', 180, 170, 'jersey', '{wash_30,no_bleach,no_tumble,iron_low}', '{GOTS,OEKO-TEX}', '{knitwear,sportswear,dress}', 600, 2, null, null, now() - interval '50 days'),
  ('d3000000-0000-0000-0000-000000000105', 'd1000000-0000-0000-0000-000000000002', 'TD-LIN-190', 'Toile de lin lavé', 'Naturel', '#D8CBB0',
   '[{"fiber":"LI","pct":100}]', 190, 145, 'plain', '{wash_40,no_bleach,tumble_low,iron_high}', '{OEKO-TEX}', '{shirt,trousers,dress,home}', 75, 4, null, null, now() - interval '45 days'),
  ('d3000000-0000-0000-0000-000000000106', 'd1000000-0000-0000-0000-000000000002', 'TD-SAT-090', 'Satin de soie', 'Rose poudré', '#E8C4C0',
   '[{"fiber":"SE","pct":100}]', 90, 114, 'satin', '{hand_wash,no_bleach,no_tumble,iron_low,dryclean_p}', '{}', '{dress,lingerie,accessories,lining}', 12, 8, null, 5, now() - interval '40 days'),
  ('d3000000-0000-0000-0000-000000000107', 'd1000000-0000-0000-0000-000000000002', 'TD-DBL-075', 'Doublure cupro', 'Gris perle', '#C9C9CB',
   '[{"fiber":"CUP","pct":100}]', 75, 140, 'plain', '{hand_wash,no_bleach,no_tumble,iron_low,dryclean_p}', '{}', '{lining}', 450, 2, null, null, now() - interval '40 days'),
  ('d3000000-0000-0000-0000-000000000108', 'd1000000-0000-0000-0000-000000000002', 'TD-MOL-300', 'Molleton gratté', 'Bleu chiné', '#5B6E8C',
   '[{"fiber":"CO","pct":80},{"fiber":"PES","pct":20}]', 300, 180, 'fleece', '{wash_30,no_bleach,tumble_low,iron_low}', '{OEKO-TEX}', '{sportswear,knitwear}', 0, null, null, null, now() - interval '35 days'),
  ('d3000000-0000-0000-0000-000000000109', 'd1000000-0000-0000-0000-000000000002', 'TD-OLD-001', 'Drap de laine (ancienne qualité)', 'Gris moyen', '#7D7D80',
   '[{"fiber":"WO","pct":100}]', 360, 150, 'twill', '{no_wash,no_bleach,no_tumble,iron_low,dryclean_p}', '{}', '{coat,jacket}', 140, 6, null, null, now() - interval '200 days'),
  ('d3000000-0000-0000-0000-00000000010a', 'd1000000-0000-0000-0000-000000000002', 'TD-DEN-340', 'Denim selvedge', 'Indigo brut', '#2A3550',
   '[{"fiber":"CO","pct":100}]', 340, 80, 'twill', '{wash_30,no_bleach,no_tumble,iron_medium}', '{OCS}', '{trousers,jacket,bags}', 260, 6, 'exact', null, now() - interval '30 days'),
  ('d3000000-0000-0000-0000-00000000010b', 'd1000000-0000-0000-0000-000000000002', 'TD-ENT-030', 'Entoilage thermocollant', 'Blanc', '#F7F7F5',
   '[{"fiber":"PES","pct":100}]', 30, 90, 'nonwoven', '{wash_40,no_bleach,no_tumble,iron_medium}', '{}', '{interlining}', 1200, 1, null, null, now() - interval '30 days'),
  ('d3000000-0000-0000-0000-00000000010c', 'd1000000-0000-0000-0000-000000000002', 'TD-TWL-210', 'Twill polyester recyclé', 'Kaki', '#6B6B3A',
   '[{"fiber":"PES","pct":100}]', 210, 150, 'twill', '{wash_40,no_bleach,tumble_low,iron_low}', '{GRS,bluesign}', '{jacket,trousers,bags,sportswear}', 300, 3, 'hidden', null, now() - interval '20 days'),
  ('d3000000-0000-0000-0000-00000000010d', 'd1000000-0000-0000-0000-000000000002', 'TD-RET-500', 'Velours lisse (retiré)', 'Noir', '#151515',
   '[{"fiber":"CO","pct":100}]', 310, 140, 'velvet', '{dryclean_p}', '{}', '{jacket}', 0, null, null, null, now() - interval '300 days');
update public.supplier_references set retired_at = now() - interval '90 days' where id = 'd3000000-0000-0000-0000-00000000010d';

-- Lanificio Biella (quantité exacte, seuil 100 m).
insert into public.supplier_references
  (id, supplier_org_id, code, name, color_name, color_hex, composition, weight_gsm, width_cm, weave, care,
   certifications, uses, stock_m, lead_time_weeks, availability_mode, created_at)
values
  ('d3000000-0000-0000-0000-000000000201', 'd1000000-0000-0000-0000-000000000003', 'LB-7710-GR', 'Flanella di lana', 'Grigio antracite', '#3D3D40',
   '[{"fiber":"WO","pct":100}]', 320, 150, 'twill', '{hand_wash,no_bleach,no_tumble,iron_low,dryclean_p}', '{RWS}', '{jacket,trousers,coat}', 480, 6, null, now() - interval '65 days'),
  ('d3000000-0000-0000-0000-000000000202', 'd1000000-0000-0000-0000-000000000003', 'LB-7710-BL', 'Flanella di lana', 'Blu notte', '#1F2A44',
   '[{"fiber":"WO","pct":100}]', 320, 150, 'twill', '{hand_wash,no_bleach,no_tumble,iron_low,dryclean_p}', '{RWS}', '{jacket,trousers,coat}', 60, 6, null, now() - interval '65 days'),
  ('d3000000-0000-0000-0000-000000000203', 'd1000000-0000-0000-0000-000000000003', 'LB-9020-CM', 'Drap cachemire', 'Cammello', '#B08A5B',
   '[{"fiber":"WO","pct":70},{"fiber":"WS","pct":30}]', 520, 150, 'twill', '{no_wash,no_bleach,no_tumble,iron_low,dryclean_p}', '{}', '{coat,jacket}', 140, 8, null, now() - interval '60 days'),
  ('d3000000-0000-0000-0000-000000000204', 'd1000000-0000-0000-0000-000000000003', 'LB-5501-NV', 'Tweed', 'Navy', '#2C3550',
   '[{"fiber":"WO","pct":85},{"fiber":"PA","pct":15}]', 410, 150, 'twill', '{no_wash,no_bleach,no_tumble,iron_medium,dryclean_p}', '{}', '{jacket,coat,skirt}', 0, 10, null, now() - interval '55 days'),
  ('d3000000-0000-0000-0000-000000000205', 'd1000000-0000-0000-0000-000000000003', 'LB-3300-AL', 'Alpaca bouclé', 'Écru', '#EFE8DA',
   '[{"fiber":"WA","pct":60},{"fiber":"WO","pct":30},{"fiber":"PA","pct":10}]', 480, 145, 'plain', '{no_wash,no_bleach,no_tumble,no_iron,dryclean_p}', '{RAF}', '{coat,jacket}', 75, 7, null, now() - interval '50 days'),
  ('d3000000-0000-0000-0000-000000000206', 'd1000000-0000-0000-0000-000000000003', 'LB-1200-PG', 'Fresco lana', 'Principe di Galles', '#6D6A64',
   '[{"fiber":"WO","pct":100}]', 240, 150, 'plain', '{hand_wash,no_bleach,no_tumble,iron_low,dryclean_p}', '{RWS}', '{jacket,trousers}', 900, 4, null, now() - interval '45 days'),
  ('d3000000-0000-0000-0000-000000000207', 'd1000000-0000-0000-0000-000000000003', 'LB-MOH-450', 'Mohair spazzolato', 'Rosa antico', '#D9A3A6',
   '[{"fiber":"WM","pct":70},{"fiber":"PA","pct":30}]', 450, 140, 'plain', '{no_wash,no_bleach,no_tumble,no_iron,dryclean_p}', '{RMS}', '{coat,knitwear}', 35, null, 'hidden', now() - interval '20 days');

-- Têxteis do Porto (disponibilité masquée) : 300 références générées pour tester la recherche et le volume.
insert into public.supplier_references
  (supplier_org_id, code, name, color_name, color_hex, composition, weight_gsm, width_cm, weave, care, certifications, uses, stock_m, lead_time_weeks)
select
  'd1000000-0000-0000-0000-000000000004',
  'TP-' || lpad(g::text, 4, '0'),
  (array['Malha jersey', 'Popelina', 'Sarja', 'Linho lavado', 'Piquet', 'Moletão', 'Cetim', 'Gaze de algodão', 'Crepe', 'Canelado'])[1 + g % 10],
  (array['Branco', 'Preto', 'Azul marinho', 'Verde garrafa', 'Bege', 'Terracota', 'Mostarda', 'Cinza mesclado', 'Rosa', 'Bordô', 'Azul céu', 'Caqui'])[1 + g % 12],
  (array['#FAFAF7', '#111111', '#1E2B4A', '#1F4D3A', '#D9C7A7', '#B5543A', '#C9A227', '#8E8E90', '#E7A9B4', '#6B1E2E', '#9CC3E6', '#7A7650'])[1 + g % 12],
  (array[
    '[{"fiber":"CO","pct":100}]', '[{"fiber":"CO","pct":95},{"fiber":"EL","pct":5}]',
    '[{"fiber":"CO","pct":65},{"fiber":"PES","pct":35}]', '[{"fiber":"LI","pct":100}]',
    '[{"fiber":"CV","pct":100}]', '[{"fiber":"CLY","pct":70},{"fiber":"LI","pct":30}]',
    '[{"fiber":"PES","pct":100}]', '[{"fiber":"CO","pct":50},{"fiber":"CMD","pct":50}]'
  ])[1 + g % 8]::jsonb,
  100 + (g * 7) % 300,
  140 + (g % 5) * 10,
  (array['jersey', 'plain', 'twill', 'plain', 'dobby', 'fleece', 'satin', 'gauze', 'crepe', 'rib'])[1 + g % 10],
  '{wash_30,no_bleach,tumble_low,iron_medium}',
  case when g % 4 = 0 then '{GOTS}'::text[] when g % 7 = 0 then '{OEKO-TEX,GRS}'::text[] else '{}'::text[] end,
  (array['{knitwear,sportswear}', '{shirt,dress}', '{trousers,jacket}', '{shirt,home}', '{knitwear}', '{sportswear}', '{dress,lining}', '{shirt,dress}', '{dress,skirt}', '{knitwear}'])[1 + g % 10]::text[],
  (g * 37) % 900,
  case when g % 3 = 0 then null else 2 + g % 6 end
from generate_series(1, 300) g;

-- Atelier Démo : grille de tailles propre -----------------------------------------------------------

insert into public.size_charts (id, org_id, name, sizes, position) values
  ('d9000000-0000-0000-0000-000000000001', 'd1000000-0000-0000-0000-000000000001', 'Enfant', array['2A', '4A', '6A', '8A', '10A', '12A'], 10),
  ('d9000000-0000-0000-0000-000000000002', 'd1000000-0000-0000-0000-000000000001', 'Homme tailleur', array['44', '46', '48', '50', '52', '54', '56'], 11);

-- Atelier Démo : matières -----------------------------------------------------------------------
-- Les matières liées reçoivent ensuite les données du fournisseur (copy_reference_to_material).

insert into public.materials
  (id, org_id, name, supplier_name, supplier_code, color_name, color_hex, atelier_stock_m, notes, tags,
   supplier_reference_id, linked_at, link_review, created_by, created_at)
values
  -- Liées à une référence publiée.
  ('d2000000-0000-0000-0000-000000000010', 'd1000000-0000-0000-0000-000000000001', 'Sergé marine — vestes', null, null, null, null, 420,
   'Qualité phare de la collection AH27. Négocié à 23,50 €/m pour 400 m.', '{AH27,favori}',
   (select id from public.supplier_references where code = 'TD-SRG-280'), now() - interval '50 days', null, 'd0000000-0000-0000-0000-000000000002', now() - interval '50 days'),
  ('d2000000-0000-0000-0000-000000000011', 'd1000000-0000-0000-0000-000000000001', 'Gabardine camel', null, null, null, null, 95, null, '{AH27}',
   'd3000000-0000-0000-0000-000000000102', now() - interval '48 days', null, 'd0000000-0000-0000-0000-000000000002', now() - interval '48 days'),
  ('d2000000-0000-0000-0000-000000000012', 'd1000000-0000-0000-0000-000000000001', 'Jersey bio gris chiné', null, null, null, null, 64, null, '{PE28,basiques}',
   'd3000000-0000-0000-0000-000000000104', now() - interval '45 days', null, 'd0000000-0000-0000-0000-000000000005', now() - interval '45 days'),
  ('d2000000-0000-0000-0000-000000000013', 'd1000000-0000-0000-0000-000000000001', 'Doublure cupro gris perle', null, null, null, null, 500, null, '{basiques}',
   'd3000000-0000-0000-0000-000000000107', now() - interval '44 days', null, 'd0000000-0000-0000-0000-000000000002', now() - interval '44 days'),
  ('d2000000-0000-0000-0000-000000000014', 'd1000000-0000-0000-0000-000000000001', 'Flanelle anthracite', null, null, null, null, 150,
   'Toucher très doux, bouloche un peu au frottement.', '{AH27}',
   'd3000000-0000-0000-0000-000000000201', now() - interval '42 days', null, 'd0000000-0000-0000-0000-000000000002', now() - interval '42 days'),
  ('d2000000-0000-0000-0000-000000000015', 'd1000000-0000-0000-0000-000000000001', 'Drap cachemire camel', null, null, null, null, 38, null, '{AH27,favori}',
   'd3000000-0000-0000-0000-000000000203', now() - interval '40 days', null, 'd0000000-0000-0000-0000-000000000005', now() - interval '40 days'),
  ('d2000000-0000-0000-0000-000000000016', 'd1000000-0000-0000-0000-000000000001', 'Velours côtelé bordeaux', null, null, null, null, 0, null, '{AH27}',
   (select id from public.supplier_references where code = 'TD-VEL-320'), now() - interval '38 days', null, 'd0000000-0000-0000-0000-000000000005', now() - interval '38 days'),
  ('d2000000-0000-0000-0000-000000000017', 'd1000000-0000-0000-0000-000000000001', 'Drap gris (ancienne qualité)', null, null, null, null, 22, 'Reste de la saison dernière.', '{chutes}',
   'd3000000-0000-0000-0000-000000000109', now() - interval '120 days', null, 'd0000000-0000-0000-0000-000000000002', now() - interval '120 days'),
  ('d2000000-0000-0000-0000-000000000018', 'd1000000-0000-0000-0000-000000000001', 'Popeline blanche bio', null, null, null, null, 210, null, '{basiques,PE28}',
   (select id from public.supplier_references where code = 'TD-POP-110'), now() - interval '36 days', null, 'd0000000-0000-0000-0000-000000000005', now() - interval '36 days'),
  ('d2000000-0000-0000-0000-000000000019', 'd1000000-0000-0000-0000-000000000001', 'Entoilage thermo léger', null, null, null, null, 300, null, '{basiques}',
   'd3000000-0000-0000-0000-00000000010b', now() - interval '35 days', null, 'd0000000-0000-0000-0000-000000000002', now() - interval '35 days'),
  ('d2000000-0000-0000-0000-00000000001a', 'd1000000-0000-0000-0000-000000000001', 'Denim selvedge brut', null, null, null, null, 48, null, '{PE28}',
   'd3000000-0000-0000-0000-00000000010a', now() - interval '25 days', null, 'd0000000-0000-0000-0000-000000000005', now() - interval '25 days'),
  ('d2000000-0000-0000-0000-00000000001b', 'd1000000-0000-0000-0000-000000000001', 'Tweed navy', null, null, null, null, 0, 'En attente de réassort (10 semaines).', '{AH27,"à recommander"}',
   'd3000000-0000-0000-0000-000000000204', now() - interval '22 days', null, 'd0000000-0000-0000-0000-000000000002', now() - interval '22 days'),
  ('d2000000-0000-0000-0000-00000000001c', 'd1000000-0000-0000-0000-000000000001', 'Satin de soie rose', null, null, null, null, 9.5, null, '{PE28}',
   'd3000000-0000-0000-0000-000000000106', now() - interval '20 days', null, 'd0000000-0000-0000-0000-000000000005', now() - interval '20 days'),
  ('d2000000-0000-0000-0000-00000000001d', 'd1000000-0000-0000-0000-000000000001', 'Crêpe écru', null, null, null, null, 72, null, '{PE28}',
   'd3000000-0000-0000-0000-000000000103', now() - interval '18 days', null, 'd0000000-0000-0000-0000-000000000005', now() - interval '18 days'),
  ('d2000000-0000-0000-0000-00000000001e', 'd1000000-0000-0000-0000-000000000001', 'Twill kaki recyclé', null, null, null, null, 130, null, '{PE28}',
   'd3000000-0000-0000-0000-00000000010c', now() - interval '15 days', null, 'd0000000-0000-0000-0000-000000000005', now() - interval '15 days'),
  ('d2000000-0000-0000-0000-00000000001f', 'd1000000-0000-0000-0000-000000000001', 'Velours lisse noir', null, null, null, null, 6, 'Référence retirée par le fournisseur : plus de réassort.', '{chutes}',
   null, null, null, 'd0000000-0000-0000-0000-000000000002', now() - interval '200 days'),

  -- Fiches propres à l'atelier : correspondances à confirmer, refusée, données partielles, cas limites.
  ('d2000000-0000-0000-0000-000000000020', 'd1000000-0000-0000-0000-000000000001', 'Flanelle grise', 'Lanificio', 'LB 7710', 'Gris', '#5A5A5E', 18,
   'Importée du vieux fichier Excel : code incomplet.', '{AH27}', null, null, 'pending', 'd0000000-0000-0000-0000-000000000005', now() - interval '10 days'),
  ('d2000000-0000-0000-0000-000000000021', 'd1000000-0000-0000-0000-000000000001', 'Popeline coton', 'Tissage Demo', 'TD-POP110X', 'Blanc cassé', '#F2EFE6', 55,
   null, '{basiques}', null, null, 'pending', 'd0000000-0000-0000-0000-000000000005', now() - interval '10 days'),
  ('d2000000-0000-0000-0000-000000000022', 'd1000000-0000-0000-0000-000000000001', 'Lin lavé naturel', 'Tissage Démo', 'TD-LIN-19', 'Naturel', '#D8CBB0', 15,
   null, '{"Capsule Lin"}', null, null, 'pending', 'd0000000-0000-0000-0000-000000000005', now() - interval '10 days'),
  ('d2000000-0000-0000-0000-000000000023', 'd1000000-0000-0000-0000-000000000001', 'Velours milleraies', 'Tissage Démo', 'TD-VEL-999', 'Bordeaux', '#6E2433', 12,
   'Ce n''est pas la même qualité que TD-VEL-320.', '{}', null, null, 'dismissed', 'd0000000-0000-0000-0000-000000000002', now() - interval '9 days'),
  ('d2000000-0000-0000-0000-000000000024', 'd1000000-0000-0000-0000-000000000001', 'Toile de coton enduite', null, null, 'Sable', '#C8B48E', 80,
   null, '{PE28}', null, null, null, 'd0000000-0000-0000-0000-000000000005', now() - interval '30 days'),
  ('d2000000-0000-0000-0000-000000000025', 'd1000000-0000-0000-0000-000000000001', 'Tulle brodé floral', 'Sophie Hallette', 'SH-TB-12', 'Noir', '#0E0E0E', 7.5,
   'Tulle brodé de fleurs ton sur ton. Très fragile : couper au cutter rotatif, pas de fer direct. ' ||
   'Prévoir 15 % de perte supplémentaire pour le raccord des motifs. Échantillon reçu le 3 septembre, ' ||
   'validé par la direction artistique. Minimum de commande : 20 m. Délai annoncé : 6 à 8 semaines.',
   '{PE28,favori,fragile}', null, null, null, 'd0000000-0000-0000-0000-000000000002', now() - interval '28 days'),
  ('d2000000-0000-0000-0000-000000000026', 'd1000000-0000-0000-0000-000000000001', 'Néoprène scuba', 'Eurojersey', 'EJ-SC-330', 'Noir', '#111111', 0,
   null, '{PE28}', null, null, null, 'd0000000-0000-0000-0000-000000000005', now() - interval '27 days'),
  ('d2000000-0000-0000-0000-000000000027', 'd1000000-0000-0000-0000-000000000001', 'Mousseline de soie', 'Bianchi Seta', 'BS-MS-04', 'Ivoire', '#F5EFE1', null,
   null, '{}', null, null, null, 'd0000000-0000-0000-0000-000000000002', now() - interval '26 days'),
  ('d2000000-0000-0000-0000-000000000028', 'd1000000-0000-0000-0000-000000000001', 'Maille côtelée', null, null, 'Vert d''eau', '#A9C8B8', 33,
   null, '{PE28}', null, null, null, 'd0000000-0000-0000-0000-000000000005', now() - interval '25 days'),
  ('d2000000-0000-0000-0000-000000000029', 'd1000000-0000-0000-0000-000000000001', 'Sergé de soie imprimé', 'Ratti', 'RT-2291', 'Multicolore', null, 14,
   'Imprimé cachemire, rapport de 64 cm.', '{PE28}', null, null, null, 'd0000000-0000-0000-0000-000000000002', now() - interval '24 days'),
  ('d2000000-0000-0000-0000-00000000002a', 'd1000000-0000-0000-0000-000000000001', 'Chanvre brut', 'Linificio', 'LN-HA-210', 'Écru', '#E4DCC8', 60,
   null, '{"Capsule Lin"}', null, null, null, 'd0000000-0000-0000-0000-000000000005', now() - interval '23 days'),
  ('d2000000-0000-0000-0000-00000000002b', 'd1000000-0000-0000-0000-000000000001', 'Polaire recyclée', 'Polartec', 'PT-200-GN', 'Vert forêt', '#2E4B3A', 40,
   null, '{}', null, null, null, 'd0000000-0000-0000-0000-000000000005', now() - interval '22 days'),
  ('d2000000-0000-0000-0000-00000000002c', 'd1000000-0000-0000-0000-000000000001', 'Coupon sans information', null, null, null, null, null,
   null, '{chutes}', null, null, null, 'd0000000-0000-0000-0000-000000000003', now() - interval '21 days'),
  ('d2000000-0000-0000-0000-00000000002d', 'd1000000-0000-0000-0000-000000000001', 'Jacquard métallisé', 'Bucol', 'BC-JQ-77', 'Or', '#C8A951', 11,
   null, '{"fin de série"}', null, null, null, 'd0000000-0000-0000-0000-000000000002', now() - interval '20 days'),
  ('d2000000-0000-0000-0000-00000000002e', 'd1000000-0000-0000-0000-000000000001',
   'Toile de coton peignée double retors grande largeur pour chemises de cérémonie et doublures de poches, qualité supérieure',
   'Compagnie Textile du Nord-Pas-de-Calais et des Flandres', 'CTNPC-2024-CHEM-DR-0001', 'Blanc optique', '#FFFFFF', 1234.56,
   null, '{basiques,"nom très long"}', null, null, null, 'd0000000-0000-0000-0000-000000000002', now() - interval '19 days'),
  ('d2000000-0000-0000-0000-00000000002f', 'd1000000-0000-0000-0000-000000000001', 'Toile « Bayadère » – rayures 3/4 & co', 'L''Atelier d''Écosse', 'AE/BY-3½', 'Rayé bleu/blanc', '#5D7FB0', 25,
   'Caractères spéciaux : é è ç ñ ü ß œ — “guillemets” ‘simples’ 50 % ✓', '{"caractères spéciaux"}', null, null, null, 'd0000000-0000-0000-0000-000000000005', now() - interval '18 days'),
  ('d2000000-0000-0000-0000-000000000030', 'd1000000-0000-0000-0000-000000000001', 'Laine bouillie', 'Loden Steiner', 'LS-WB-450', 'Rouge', '#B3261E', 27,
   null, '{AH27}', null, null, null, 'd0000000-0000-0000-0000-000000000002', now() - interval '17 days'),
  ('d2000000-0000-0000-0000-000000000031', 'd1000000-0000-0000-0000-000000000001', 'Sergé lyocell', 'Lenzing Partner', 'LP-TC-180', 'Sable', '#D6C3A0', 88,
   null, '{PE28}', null, null, null, 'd0000000-0000-0000-0000-000000000005', now() - interval '16 days'),
  ('d2000000-0000-0000-0000-000000000032', 'd1000000-0000-0000-0000-000000000001', 'Jersey modal', null, 'MOD-92', 'Noir', '#141414', 120,
   null, '{basiques}', null, null, null, 'd0000000-0000-0000-0000-000000000005', now() - interval '14 days'),
  ('d2000000-0000-0000-0000-000000000033', 'd1000000-0000-0000-0000-000000000001', 'Polyamide déperlant', 'Schoeller', 'SC-DRY-95', 'Orange', '#E36A1E', 42,
   null, '{PE28}', null, null, null, 'd0000000-0000-0000-0000-000000000005', now() - interval '12 days'),
  ('d2000000-0000-0000-0000-000000000034', 'd1000000-0000-0000-0000-000000000001', 'Coton ciré', 'British Millerain', 'BM-WX-8', 'Jaune moutarde', '#C9A227', 19,
   null, '{AH27}', null, null, null, 'd0000000-0000-0000-0000-000000000002', now() - interval '6 days'),
  ('d2000000-0000-0000-0000-000000000035', 'd1000000-0000-0000-0000-000000000001', 'Gaze de coton', null, null, 'Rose pâle', '#F1D3D0', 46,
   null, '{PE28}', null, null, null, 'd0000000-0000-0000-0000-000000000005', now() - interval '2 days'),
  ('d2000000-0000-0000-0000-000000000036', 'd1000000-0000-0000-0000-000000000001', 'Dentelle de Calais', 'Solstiss', 'SO-DC-881', 'Bleu ciel', '#9CC3E6', 3,
   null, '{PE28,fragile}', null, null, null, 'd0000000-0000-0000-0000-000000000002', now() - interval '1 day');

-- Données techniques des fiches propres.
insert into public.textile_specs (material_id, composition, weight_gsm, width_cm, weave, care, certifications, uses) values
  ('d2000000-0000-0000-0000-00000000001f', '[{"fiber":"CO","pct":100}]', 310, 140, 'velvet', '{dryclean_p}', '{}', '{jacket}'),
  ('d2000000-0000-0000-0000-000000000020', '[{"fiber":"WO","pct":100}]', 320, 150, 'twill', '{hand_wash,dryclean_p}', '{}', '{trousers}'),
  ('d2000000-0000-0000-0000-000000000021', '[{"fiber":"CO","pct":100}]', 115, 150, 'plain', '{wash_40}', '{}', '{shirt}'),
  ('d2000000-0000-0000-0000-000000000022', '[{"fiber":"LI","pct":100}]', 190, 145, 'plain', '{}', '{}', '{shirt,trousers}'),
  ('d2000000-0000-0000-0000-000000000023', '[{"fiber":"CO","pct":98},{"fiber":"EL","pct":2}]', 290, 145, 'corduroy', '{wash_30}', '{}', '{trousers}'),
  ('d2000000-0000-0000-0000-000000000024', '[{"fiber":"CO","pct":75},{"fiber":"PES","pct":25}]', 260, 145, 'plain', '{wash_30,no_bleach,no_tumble,no_iron}', '{}', '{bags,footwear,coat}'),
  ('d2000000-0000-0000-0000-000000000025', '[{"fiber":"PA","pct":85},{"fiber":"PES","pct":15}]', 60, 130, 'lace', '{hand_wash,no_bleach,no_tumble,no_iron,dryclean_p}', '{OEKO-TEX}', '{dress,lingerie}'),
  ('d2000000-0000-0000-0000-000000000026', '[{"fiber":"PES","pct":92},{"fiber":"EL","pct":8}]', 330, 150, 'jersey', '{wash_30,no_bleach,no_tumble,no_iron}', '{}', '{dress,skirt,sportswear}'),
  ('d2000000-0000-0000-0000-000000000027', '[{"fiber":"SE","pct":100}]', 40, 135, 'plain', '{hand_wash,no_bleach,no_tumble,iron_low,dryclean_p}', '{}', '{dress,shirt,lingerie}'),
  ('d2000000-0000-0000-0000-000000000028', '[{"fiber":"CO","pct":95},{"fiber":"EL","pct":5}]', 220, 90, 'rib', '{wash_30,no_tumble}', '{GOTS}', '{knitwear}'),
  ('d2000000-0000-0000-0000-000000000029', '[{"fiber":"SE","pct":100}]', 75, 140, 'twill', '{dryclean_p}', '{}', '{dress,shirt,accessories}'),
  ('d2000000-0000-0000-0000-00000000002a', '[{"fiber":"HA","pct":100}]', 210, 150, 'plain', '{wash_40,iron_high}', '{OCS}', '{trousers,home}'),
  ('d2000000-0000-0000-0000-00000000002b', '[{"fiber":"PES","pct":100}]', 200, 155, 'fleece', '{wash_30,no_bleach,tumble_low,no_iron}', '{GRS,bluesign}', '{sportswear}'),
  ('d2000000-0000-0000-0000-00000000002c', '[]', null, null, null, '{}', '{}', '{}'),
  ('d2000000-0000-0000-0000-00000000002d', '[{"fiber":"PES","pct":72},{"fiber":"PA","pct":18},{"fiber":"OT","pct":10}]', 280, 140, 'jacquard', '{dryclean_f}', '{}', '{jacket,dress,accessories}'),
  ('d2000000-0000-0000-0000-00000000002e', '[{"fiber":"CO","pct":100}]', 120, 280, 'plain', '{wash_60,bleach,tumble_normal,iron_high,wet_clean}', '{GOTS,OEKO-TEX,OCS,Cradle to Cradle}', '{shirt,lining,home}'),
  ('d2000000-0000-0000-0000-00000000002f', '[{"fiber":"CO","pct":37.5},{"fiber":"LI","pct":37.5},{"fiber":"CV","pct":25}]', 165, 145, 'dobby', '{wash_30}', '{}', '{shirt,dress,home}'),
  ('d2000000-0000-0000-0000-000000000030', '[{"fiber":"WO","pct":100}]', 450, 150, 'fleece', '{no_wash,dryclean_p}', '{}', '{coat,jacket}'),
  ('d2000000-0000-0000-0000-000000000031', '[{"fiber":"CLY","pct":100}]', 180, 145, 'twill', '{wash_30,no_bleach,no_tumble,iron_low}', '{EU Ecolabel}', '{trousers,shirt,dress}'),
  ('d2000000-0000-0000-0000-000000000032', '[{"fiber":"CMD","pct":92},{"fiber":"EL","pct":8}]', 200, 160, 'jersey', '{wash_30,no_tumble}', '{OEKO-TEX}', '{knitwear,dress,lingerie}'),
  ('d2000000-0000-0000-0000-000000000033', '[{"fiber":"PA","pct":100}]', 95, 140, 'plain', '{wash_30,no_bleach,tumble_low,no_iron,no_dryclean}', '{bluesign}', '{sportswear,jacket,coat}'),
  ('d2000000-0000-0000-0000-000000000034', '[{"fiber":"CO","pct":100}]', 270, 150, 'plain', '{no_wash,no_tumble,no_iron,no_dryclean}', '{}', '{coat,jacket,bags}'),
  ('d2000000-0000-0000-0000-000000000035', '[{"fiber":"CO","pct":100}]', 70, 135, 'gauze', '{wash_30,no_tumble}', '{GOTS}', '{shirt,dress,home}'),
  ('d2000000-0000-0000-0000-000000000036', '[{"fiber":"PA","pct":90},{"fiber":"EL","pct":10}]', 45, 120, 'lace', '{hand_wash,no_tumble,no_iron}', '{}', '{lingerie,dress}');

-- Copie des données publiées vers les matières liées.
select public.copy_reference_to_material(id, supplier_reference_id)
from public.materials
where org_id = 'd1000000-0000-0000-0000-000000000001' and supplier_reference_id is not null;

-- Matières déjà présentes dans seed.sql : étiquettes, dates variées.
update public.materials set tags = '{AH27}', created_at = now() - interval '90 days' where id = 'd2000000-0000-0000-0000-000000000001';
update public.materials set tags = '{AH27}', created_at = now() - interval '85 days' where id = 'd2000000-0000-0000-0000-000000000002';
update public.materials set tags = '{basiques}', created_at = now() - interval '80 days' where id = 'd2000000-0000-0000-0000-000000000003';

-- Prix (visibles par les Admins et Éditeurs seulement). Quelques matières restent sans prix.
insert into public.material_prices (material_id, org_id, price_per_m) values
  ('d2000000-0000-0000-0000-000000000001', 'd1000000-0000-0000-0000-000000000001', 24.90),
  ('d2000000-0000-0000-0000-000000000002', 'd1000000-0000-0000-0000-000000000001', 14.20),
  ('d2000000-0000-0000-0000-000000000003', 'd1000000-0000-0000-0000-000000000001', 5.80),
  ('d2000000-0000-0000-0000-000000000010', 'd1000000-0000-0000-0000-000000000001', 23.50),
  ('d2000000-0000-0000-0000-000000000011', 'd1000000-0000-0000-0000-000000000001', 16.80),
  ('d2000000-0000-0000-0000-000000000012', 'd1000000-0000-0000-0000-000000000001', 9.40),
  ('d2000000-0000-0000-0000-000000000013', 'd1000000-0000-0000-0000-000000000001', 7.90),
  ('d2000000-0000-0000-0000-000000000014', 'd1000000-0000-0000-0000-000000000001', 38.00),
  ('d2000000-0000-0000-0000-000000000015', 'd1000000-0000-0000-0000-000000000001', 68.00),
  ('d2000000-0000-0000-0000-000000000016', 'd1000000-0000-0000-0000-000000000001', 19.50),
  ('d2000000-0000-0000-0000-000000000017', 'd1000000-0000-0000-0000-000000000001', 21.00),
  ('d2000000-0000-0000-0000-000000000018', 'd1000000-0000-0000-0000-000000000001', 8.60),
  ('d2000000-0000-0000-0000-000000000019', 'd1000000-0000-0000-0000-000000000001', 2.10),
  ('d2000000-0000-0000-0000-00000000001a', 'd1000000-0000-0000-0000-000000000001', 26.00),
  ('d2000000-0000-0000-0000-00000000001b', 'd1000000-0000-0000-0000-000000000001', 34.50),
  ('d2000000-0000-0000-0000-00000000001c', 'd1000000-0000-0000-0000-000000000001', 42.00),
  ('d2000000-0000-0000-0000-00000000001d', 'd1000000-0000-0000-0000-000000000001', 11.30),
  ('d2000000-0000-0000-0000-00000000001e', 'd1000000-0000-0000-0000-000000000001', 12.75),
  ('d2000000-0000-0000-0000-000000000020', 'd1000000-0000-0000-0000-000000000001', 36.00),
  ('d2000000-0000-0000-0000-000000000022', 'd1000000-0000-0000-0000-000000000001', 13.90),
  ('d2000000-0000-0000-0000-000000000024', 'd1000000-0000-0000-0000-000000000001', 15.00),
  ('d2000000-0000-0000-0000-000000000025', 'd1000000-0000-0000-0000-000000000001', 145.00),
  ('d2000000-0000-0000-0000-000000000026', 'd1000000-0000-0000-0000-000000000001', 18.00),
  ('d2000000-0000-0000-0000-000000000027', 'd1000000-0000-0000-0000-000000000001', 29.00),
  ('d2000000-0000-0000-0000-000000000029', 'd1000000-0000-0000-0000-000000000001', 58.00),
  ('d2000000-0000-0000-0000-00000000002a', 'd1000000-0000-0000-0000-000000000001', 14.50),
  ('d2000000-0000-0000-0000-00000000002b', 'd1000000-0000-0000-0000-000000000001', 11.00),
  ('d2000000-0000-0000-0000-00000000002d', 'd1000000-0000-0000-0000-000000000001', 0.00),
  ('d2000000-0000-0000-0000-00000000002e', 'd1000000-0000-0000-0000-000000000001', 9999.99),
  ('d2000000-0000-0000-0000-000000000030', 'd1000000-0000-0000-0000-000000000001', 31.00),
  ('d2000000-0000-0000-0000-000000000031', 'd1000000-0000-0000-0000-000000000001', 13.20),
  ('d2000000-0000-0000-0000-000000000032', 'd1000000-0000-0000-0000-000000000001', 10.40),
  ('d2000000-0000-0000-0000-000000000033', 'd1000000-0000-0000-0000-000000000001', 22.00),
  ('d2000000-0000-0000-0000-000000000034', 'd1000000-0000-0000-0000-000000000001', 27.50);

-- Studio d'Atelier Démo ---------------------------------------------------------------------------

insert into public.collections (id, org_id, name, created_by, created_at) values
  ('d4000000-0000-0000-0000-000000000001', 'd1000000-0000-0000-0000-000000000001', 'Automne-Hiver 2027', 'd0000000-0000-0000-0000-000000000002', now() - interval '60 days'),
  ('d4000000-0000-0000-0000-000000000002', 'd1000000-0000-0000-0000-000000000001', 'Printemps-Été 2028', 'd0000000-0000-0000-0000-000000000005', now() - interval '30 days'),
  ('d4000000-0000-0000-0000-000000000003', 'd1000000-0000-0000-0000-000000000001', 'Capsule Lin & Chanvre', 'd0000000-0000-0000-0000-000000000005', now() - interval '20 days'),
  ('d4000000-0000-0000-0000-000000000004', 'd1000000-0000-0000-0000-000000000001', 'Archives 2026', 'd0000000-0000-0000-0000-000000000002', now() - interval '300 days'),
  ('d4000000-0000-0000-0000-000000000005', 'd1000000-0000-0000-0000-000000000001', 'Nouvelle collection (vide)', 'd0000000-0000-0000-0000-000000000002', now() - interval '1 day');

insert into public.models
  (id, org_id, collection_id, name, reference, product_type, waste_pct, status, size_chart_id, base_size, grade_pct, prototype_count, created_by, created_at)
values
  -- Automne-Hiver 2027
  ('d5000000-0000-0000-0000-000000000001', 'd1000000-0000-0000-0000-000000000001', 'd4000000-0000-0000-0000-000000000001',
   'Veste croisée Hugo', 'AH27-VE-01', 'garment', 8, 'in_production', (select id from public.size_charts where code = 'eu'), '40', 4, 3, 'd0000000-0000-0000-0000-000000000002', now() - interval '58 days'),
  ('d5000000-0000-0000-0000-000000000002', 'd1000000-0000-0000-0000-000000000001', 'd4000000-0000-0000-0000-000000000001',
   'Pantalon large Iris', 'AH27-PA-02', 'garment', 6, 'validated', (select id from public.size_charts where code = 'eu'), null, 3, 2, 'd0000000-0000-0000-0000-000000000005', now() - interval '55 days'),
  ('d5000000-0000-0000-0000-000000000003', 'd1000000-0000-0000-0000-000000000001', 'd4000000-0000-0000-0000-000000000001',
   'Manteau cocon Alba', 'AH27-MA-03', 'garment', 10, 'prototype', (select id from public.size_charts where code = 'alpha'), 'M', 5, 2, 'd0000000-0000-0000-0000-000000000002', now() - interval '50 days'),
  ('d5000000-0000-0000-0000-000000000004', 'd1000000-0000-0000-0000-000000000001', 'd4000000-0000-0000-0000-000000000001',
   'Robe chemise Lou', 'AH27-RO-04', 'garment', 8, 'idea', null, null, 4, 1, 'd0000000-0000-0000-0000-000000000005', now() - interval '45 days'),
  ('d5000000-0000-0000-0000-000000000005', 'd1000000-0000-0000-0000-000000000001', 'd4000000-0000-0000-0000-000000000001',
   'Chemise Jules', 'AH27-CH-05', 'garment', 8, 'prototype', (select id from public.size_charts where code = 'alpha'), null, 4, 4, 'd0000000-0000-0000-0000-000000000005', now() - interval '40 days'),
  ('d5000000-0000-0000-0000-000000000006', 'd1000000-0000-0000-0000-000000000001', 'd4000000-0000-0000-0000-000000000001',
   'Sweat molleton Nils', 'AH27-SW-06', 'garment', 8, 'abandoned', null, null, 4, 1, 'd0000000-0000-0000-0000-000000000005', now() - interval '38 days'),
  ('d5000000-0000-0000-0000-000000000007', 'd1000000-0000-0000-0000-000000000001', 'd4000000-0000-0000-0000-000000000001',
   'Jupe portefeuille Rose (sans nomenclature)', null, 'garment', 8, 'idea', null, null, 4, 1, 'd0000000-0000-0000-0000-000000000005', now() - interval '3 days'),
  -- Printemps-Été 2028
  ('d5000000-0000-0000-0000-000000000008', 'd1000000-0000-0000-0000-000000000001', 'd4000000-0000-0000-0000-000000000002',
   'Sneaker toile Sol', 'PE28-SN-01', 'footwear', 12, 'prototype', (select id from public.size_charts where code = 'shoes'), '40', 3, 6, 'd0000000-0000-0000-0000-000000000005', now() - interval '28 days'),
  ('d5000000-0000-0000-0000-000000000009', 'd1000000-0000-0000-0000-000000000001', 'd4000000-0000-0000-0000-000000000002',
   'Cabas Lina', 'PE28-SA-02', 'leather_goods', 10, 'validated', (select id from public.size_charts where code = 'one'), null, 4, 2, 'd0000000-0000-0000-0000-000000000005', now() - interval '26 days'),
  ('d5000000-0000-0000-0000-00000000000a', 'd1000000-0000-0000-0000-000000000001', 'd4000000-0000-0000-0000-000000000002',
   'Foulard Mila', 'PE28-AC-03', 'accessory', 5, 'idea', (select id from public.size_charts where code = 'one'), null, 4, 1, 'd0000000-0000-0000-0000-000000000002', now() - interval '24 days'),
  ('d5000000-0000-0000-0000-00000000000b', 'd1000000-0000-0000-0000-000000000001', 'd4000000-0000-0000-0000-000000000002',
   'Robe enfant Capucine', 'PE28-EN-04', 'garment', 8, 'prototype', 'd9000000-0000-0000-0000-000000000001', '6A', 6, 2, 'd0000000-0000-0000-0000-000000000005', now() - interval '20 days'),
  ('d5000000-0000-0000-0000-00000000000c', 'd1000000-0000-0000-0000-000000000001', 'd4000000-0000-0000-0000-000000000002',
   'Short Côme', 'PE28-SH-05', 'garment', 8, 'validated', (select id from public.size_charts where code = 'alpha'), 'M', 4, 1, 'd0000000-0000-0000-0000-000000000005', now() - interval '18 days'),
  ('d5000000-0000-0000-0000-00000000000d', 'd1000000-0000-0000-0000-000000000001', 'd4000000-0000-0000-0000-000000000002',
   'Costume Arthur', 'PE28-CO-06', 'garment', 7, 'idea', 'd9000000-0000-0000-0000-000000000002', '50', 4, 1, 'd0000000-0000-0000-0000-000000000002', now() - interval '5 days'),
  -- Capsule Lin & Chanvre
  ('d5000000-0000-0000-0000-00000000000e', 'd1000000-0000-0000-0000-000000000001', 'd4000000-0000-0000-0000-000000000003',
   'Chemise lin Basile', 'CL-CH-01', 'garment', 8, 'in_production', (select id from public.size_charts where code = 'alpha'), null, 4, 2, 'd0000000-0000-0000-0000-000000000005', now() - interval '19 days'),
  ('d5000000-0000-0000-0000-00000000000f', 'd1000000-0000-0000-0000-000000000001', 'd4000000-0000-0000-0000-000000000003',
   'Pantalon chanvre Elio', 'CL-PA-02', 'garment', 8, 'idea', null, null, 4, 1, 'd0000000-0000-0000-0000-000000000005', now() - interval '15 days'),
  -- Archives 2026 (livrés plus bas, abandonné)
  ('d5000000-0000-0000-0000-000000000010', 'd1000000-0000-0000-0000-000000000001', 'd4000000-0000-0000-0000-000000000004',
   'Trench Marcel', 'AH26-TR-01', 'garment', 8, 'in_production', null, null, 4, 2, 'd0000000-0000-0000-0000-000000000002', now() - interval '290 days'),
  ('d5000000-0000-0000-0000-000000000011', 'd1000000-0000-0000-0000-000000000001', 'd4000000-0000-0000-0000-000000000004',
   'Blazer Louis', 'AH26-BL-02', 'garment', 8, 'in_production', null, null, 4, 2, 'd0000000-0000-0000-0000-000000000002', now() - interval '280 days'),
  ('d5000000-0000-0000-0000-000000000012', 'd1000000-0000-0000-0000-000000000001', 'd4000000-0000-0000-0000-000000000004',
   'Gilet Blanche', 'AH26-GI-03', 'garment', 8, 'abandoned', null, null, 4, 1, 'd0000000-0000-0000-0000-000000000002', now() - interval '270 days');

-- Coloris (le premier est créé avec le modèle).
update public.colorways c set name = v.name, color_hex = v.hex
from (values
  ('d5000000-0000-0000-0000-000000000001'::uuid, 'Marine', '#2F4A6B'),
  ('d5000000-0000-0000-0000-000000000002'::uuid, 'Camel', '#B9A58B'),
  ('d5000000-0000-0000-0000-000000000005'::uuid, 'Blanc', '#F4F2EC'),
  ('d5000000-0000-0000-0000-000000000008'::uuid, 'Sable', '#C8B48E'),
  ('d5000000-0000-0000-0000-00000000000b'::uuid, 'Rose', '#E8C4C0'),
  ('d5000000-0000-0000-0000-00000000000e'::uuid, 'Naturel', '#D8CBB0')
) v (model_id, name, hex)
where c.model_id = v.model_id and c.position = 0;

insert into public.colorways (id, model_id, org_id, name, color_hex, position) values
  ('d6000000-0000-0000-0000-000000000001', 'd5000000-0000-0000-0000-000000000001', 'd1000000-0000-0000-0000-000000000001', 'Anthracite', '#3D3D40', 1),
  ('d6000000-0000-0000-0000-000000000002', 'd5000000-0000-0000-0000-000000000002', 'd1000000-0000-0000-0000-000000000001', 'Anthracite', '#3D3D40', 1),
  ('d6000000-0000-0000-0000-000000000003', 'd5000000-0000-0000-0000-000000000002', 'd1000000-0000-0000-0000-000000000001', 'Bordeaux', '#7A2E3A', 2),
  ('d6000000-0000-0000-0000-000000000004', 'd5000000-0000-0000-0000-000000000005', 'd1000000-0000-0000-0000-000000000001', 'Écru', '#EDE6D6', 1),
  ('d6000000-0000-0000-0000-000000000005', 'd5000000-0000-0000-0000-000000000008', 'd1000000-0000-0000-0000-000000000001', 'Kaki', '#6B6B3A', 1),
  ('d6000000-0000-0000-0000-000000000006', 'd5000000-0000-0000-0000-00000000000b', 'd1000000-0000-0000-0000-000000000001', 'Vert d''eau', '#A9C8B8', 1),
  ('d6000000-0000-0000-0000-000000000007', 'd5000000-0000-0000-0000-00000000000e', 'd1000000-0000-0000-0000-000000000001', 'Écru chanvre', '#E4DCC8', 1),
  ('d6000000-0000-0000-0000-000000000008', 'd5000000-0000-0000-0000-00000000000a', 'd1000000-0000-0000-0000-000000000001', 'Imprimé', null, 1);

-- Nomenclatures (rôles intégrés et un rôle libre).
insert into public.model_materials (colorway_id, org_id, material_id, role, consumption, position, proto_loss_pct) values
  -- Veste Hugo — Marine / Anthracite
  ((select id from public.colorways where model_id = 'd5000000-0000-0000-0000-000000000001' and position = 0), 'd1000000-0000-0000-0000-000000000001', 'd2000000-0000-0000-0000-000000000010', 'main', 1.85, 0, 25),
  ((select id from public.colorways where model_id = 'd5000000-0000-0000-0000-000000000001' and position = 0), 'd1000000-0000-0000-0000-000000000001', 'd2000000-0000-0000-0000-000000000013', 'lining', 1.40, 1, 25),
  ((select id from public.colorways where model_id = 'd5000000-0000-0000-0000-000000000001' and position = 0), 'd1000000-0000-0000-0000-000000000001', 'd2000000-0000-0000-0000-000000000019', 'interfacing', 0.55, 2, 40),
  ('d6000000-0000-0000-0000-000000000001', 'd1000000-0000-0000-0000-000000000001', 'd2000000-0000-0000-0000-000000000014', 'main', 1.85, 0, 25),
  ('d6000000-0000-0000-0000-000000000001', 'd1000000-0000-0000-0000-000000000001', 'd2000000-0000-0000-0000-000000000013', 'lining', 1.40, 1, 25),
  ('d6000000-0000-0000-0000-000000000001', 'd1000000-0000-0000-0000-000000000001', 'd2000000-0000-0000-0000-000000000019', 'interfacing', 0.55, 2, 40),
  -- Pantalon Iris — Camel / Anthracite / Bordeaux
  ((select id from public.colorways where model_id = 'd5000000-0000-0000-0000-000000000002' and position = 0), 'd1000000-0000-0000-0000-000000000001', 'd2000000-0000-0000-0000-000000000011', 'main', 1.45, 0, 25),
  ((select id from public.colorways where model_id = 'd5000000-0000-0000-0000-000000000002' and position = 0), 'd1000000-0000-0000-0000-000000000001', 'd2000000-0000-0000-0000-000000000018', 'pocketing', 0.25, 1, 25),
  ('d6000000-0000-0000-0000-000000000002', 'd1000000-0000-0000-0000-000000000001', 'd2000000-0000-0000-0000-000000000014', 'main', 1.45, 0, 25),
  ('d6000000-0000-0000-0000-000000000002', 'd1000000-0000-0000-0000-000000000001', 'd2000000-0000-0000-0000-000000000018', 'pocketing', 0.25, 1, 25),
  ('d6000000-0000-0000-0000-000000000003', 'd1000000-0000-0000-0000-000000000001', 'd2000000-0000-0000-0000-000000000016', 'main', 1.50, 0, 25),
  ('d6000000-0000-0000-0000-000000000003', 'd1000000-0000-0000-0000-000000000001', 'd2000000-0000-0000-0000-000000000018', 'pocketing', 0.25, 1, 25),
  -- Manteau Alba
  ((select id from public.colorways where model_id = 'd5000000-0000-0000-0000-000000000003' and position = 0), 'd1000000-0000-0000-0000-000000000001', 'd2000000-0000-0000-0000-000000000015', 'main', 2.60, 0, 30),
  ((select id from public.colorways where model_id = 'd5000000-0000-0000-0000-000000000003' and position = 0), 'd1000000-0000-0000-0000-000000000001', 'd2000000-0000-0000-0000-000000000013', 'lining', 2.10, 1, 25),
  ((select id from public.colorways where model_id = 'd5000000-0000-0000-0000-000000000003' and position = 0), 'd1000000-0000-0000-0000-000000000001', 'd2000000-0000-0000-0000-000000000019', 'interfacing', 0.80, 2, 25),
  ((select id from public.colorways where model_id = 'd5000000-0000-0000-0000-000000000003' and position = 0), 'd1000000-0000-0000-0000-000000000001', 'd2000000-0000-0000-0000-00000000001b', 'contrast', 0.30, 3, 25),
  -- Robe Lou (statut Idée : n'alerte pas)
  ((select id from public.colorways where model_id = 'd5000000-0000-0000-0000-000000000004' and position = 0), 'd1000000-0000-0000-0000-000000000001', 'd2000000-0000-0000-0000-00000000001d', 'main', 2.20, 0, 25),
  ((select id from public.colorways where model_id = 'd5000000-0000-0000-0000-000000000004' and position = 0), 'd1000000-0000-0000-0000-000000000001', 'd2000000-0000-0000-0000-000000000019', 'interfacing', 0.15, 1, 25),
  -- Chemise Jules — Blanc / Écru
  ((select id from public.colorways where model_id = 'd5000000-0000-0000-0000-000000000005' and position = 0), 'd1000000-0000-0000-0000-000000000001', 'd2000000-0000-0000-0000-000000000018', 'main', 1.70, 0, 25),
  ((select id from public.colorways where model_id = 'd5000000-0000-0000-0000-000000000005' and position = 0), 'd1000000-0000-0000-0000-000000000001', 'd2000000-0000-0000-0000-000000000019', 'interfacing', 0.20, 1, 25),
  ('d6000000-0000-0000-0000-000000000004', 'd1000000-0000-0000-0000-000000000001', 'd2000000-0000-0000-0000-00000000001d', 'main', 1.70, 0, 25),
  ('d6000000-0000-0000-0000-000000000004', 'd1000000-0000-0000-0000-000000000001', 'd2000000-0000-0000-0000-000000000019', 'interfacing', 0.20, 1, 25),
  -- Sweat Nils (abandonné)
  ((select id from public.colorways where model_id = 'd5000000-0000-0000-0000-000000000006' and position = 0), 'd1000000-0000-0000-0000-000000000001', 'd2000000-0000-0000-0000-00000000002b', 'main', 1.60, 0, 25),
  ((select id from public.colorways where model_id = 'd5000000-0000-0000-0000-000000000006' and position = 0), 'd1000000-0000-0000-0000-000000000001', 'd2000000-0000-0000-0000-000000000028', 'rib', 0.20, 1, 25),
  -- Sneaker Sol — Sable / Kaki (chaussure)
  ((select id from public.colorways where model_id = 'd5000000-0000-0000-0000-000000000008' and position = 0), 'd1000000-0000-0000-0000-000000000001', 'd2000000-0000-0000-0000-000000000024', 'upper', 0.35, 0, 60),
  ((select id from public.colorways where model_id = 'd5000000-0000-0000-0000-000000000008' and position = 0), 'd1000000-0000-0000-0000-000000000001', 'd2000000-0000-0000-0000-000000000013', 'lining', 0.25, 1, 25),
  ((select id from public.colorways where model_id = 'd5000000-0000-0000-0000-000000000008' and position = 0), 'd1000000-0000-0000-0000-000000000001', 'd2000000-0000-0000-0000-00000000002a', 'reinforcement', 0.08, 2, 25),
  ('d6000000-0000-0000-0000-000000000005', 'd1000000-0000-0000-0000-000000000001', 'd2000000-0000-0000-0000-00000000001e', 'upper', 0.35, 0, 60),
  ('d6000000-0000-0000-0000-000000000005', 'd1000000-0000-0000-0000-000000000001', 'd2000000-0000-0000-0000-000000000013', 'lining', 0.25, 1, 25),
  -- Cabas Lina (maroquinerie)
  ((select id from public.colorways where model_id = 'd5000000-0000-0000-0000-000000000009' and position = 0), 'd1000000-0000-0000-0000-000000000001', 'd2000000-0000-0000-0000-00000000001a', 'exterior', 0.90, 0, 25),
  ((select id from public.colorways where model_id = 'd5000000-0000-0000-0000-000000000009' and position = 0), 'd1000000-0000-0000-0000-000000000001', 'd2000000-0000-0000-0000-000000000018', 'lining', 0.80, 1, 25),
  ((select id from public.colorways where model_id = 'd5000000-0000-0000-0000-000000000009' and position = 0), 'd1000000-0000-0000-0000-000000000001', 'd2000000-0000-0000-0000-00000000001a', 'strap', 0.25, 2, 25),
  -- Foulard Mila (accessoire, 2 coloris)
  ((select id from public.colorways where model_id = 'd5000000-0000-0000-0000-00000000000a' and position = 0), 'd1000000-0000-0000-0000-000000000001', 'd2000000-0000-0000-0000-00000000001c', 'main', 0.95, 0, 100),
  ('d6000000-0000-0000-0000-000000000008', 'd1000000-0000-0000-0000-000000000001', 'd2000000-0000-0000-0000-000000000029', 'main', 0.95, 0, 100),
  -- Robe Capucine (grille propre, rôle libre « Smocks »)
  ((select id from public.colorways where model_id = 'd5000000-0000-0000-0000-00000000000b' and position = 0), 'd1000000-0000-0000-0000-000000000001', 'd2000000-0000-0000-0000-000000000035', 'main', 1.10, 0, 25),
  ((select id from public.colorways where model_id = 'd5000000-0000-0000-0000-00000000000b' and position = 0), 'd1000000-0000-0000-0000-000000000001', 'd2000000-0000-0000-0000-000000000036', 'Smocks', 0.12, 1, 80),
  ('d6000000-0000-0000-0000-000000000006', 'd1000000-0000-0000-0000-000000000001', 'd2000000-0000-0000-0000-000000000028', 'main', 1.10, 0, 25),
  -- Short Côme (contient la qualité qui va être retirée)
  ((select id from public.colorways where model_id = 'd5000000-0000-0000-0000-00000000000c' and position = 0), 'd1000000-0000-0000-0000-000000000001', 'd2000000-0000-0000-0000-000000000031', 'main', 0.95, 0, 25),
  ((select id from public.colorways where model_id = 'd5000000-0000-0000-0000-00000000000c' and position = 0), 'd1000000-0000-0000-0000-000000000001', 'd2000000-0000-0000-0000-000000000017', 'contrast', 0.10, 1, 25),
  -- Costume Arthur
  ((select id from public.colorways where model_id = 'd5000000-0000-0000-0000-00000000000d' and position = 0), 'd1000000-0000-0000-0000-000000000001', 'd2000000-0000-0000-0000-000000000001', 'main', 3.20, 0, 25),
  ((select id from public.colorways where model_id = 'd5000000-0000-0000-0000-00000000000d' and position = 0), 'd1000000-0000-0000-0000-000000000001', 'd2000000-0000-0000-0000-000000000003', 'lining', 2.00, 1, 25),
  -- Chemise lin Basile — Naturel / Écru chanvre
  ((select id from public.colorways where model_id = 'd5000000-0000-0000-0000-00000000000e' and position = 0), 'd1000000-0000-0000-0000-000000000001', 'd2000000-0000-0000-0000-000000000022', 'main', 1.75, 0, 25),
  ((select id from public.colorways where model_id = 'd5000000-0000-0000-0000-00000000000e' and position = 0), 'd1000000-0000-0000-0000-000000000001', 'd2000000-0000-0000-0000-000000000019', 'interfacing', 0.20, 1, 25),
  ('d6000000-0000-0000-0000-000000000007', 'd1000000-0000-0000-0000-000000000001', 'd2000000-0000-0000-0000-00000000002a', 'main', 1.75, 0, 25),
  ('d6000000-0000-0000-0000-000000000007', 'd1000000-0000-0000-0000-000000000001', 'd2000000-0000-0000-0000-000000000019', 'interfacing', 0.20, 1, 25),
  -- Pantalon Elio
  ((select id from public.colorways where model_id = 'd5000000-0000-0000-0000-00000000000f' and position = 0), 'd1000000-0000-0000-0000-000000000001', 'd2000000-0000-0000-0000-00000000002a', 'main', 1.30, 0, 25),
  -- Archives
  ((select id from public.colorways where model_id = 'd5000000-0000-0000-0000-000000000010' and position = 0), 'd1000000-0000-0000-0000-000000000001', 'd2000000-0000-0000-0000-000000000002', 'main', 2.80, 0, 25),
  ((select id from public.colorways where model_id = 'd5000000-0000-0000-0000-000000000011' and position = 0), 'd1000000-0000-0000-0000-000000000001', 'd2000000-0000-0000-0000-000000000001', 'main', 1.90, 0, 25),
  ((select id from public.colorways where model_id = 'd5000000-0000-0000-0000-000000000012' and position = 0), 'd1000000-0000-0000-0000-000000000001', 'd2000000-0000-0000-0000-000000000030', 'main', 1.20, 0, 25);

-- Quantités sans grille.
update public.colorways set quantity = 120 where id = (select id from public.colorways where model_id = 'd5000000-0000-0000-0000-000000000004' and position = 0);
update public.colorways set quantity = 60  where id = (select id from public.colorways where model_id = 'd5000000-0000-0000-0000-000000000006' and position = 0);
update public.colorways set quantity = 45  where id = (select id from public.colorways where model_id = 'd5000000-0000-0000-0000-00000000000f' and position = 0);
update public.colorways set quantity = 220 where id = (select id from public.colorways where model_id = 'd5000000-0000-0000-0000-000000000010' and position = 0);
update public.colorways set quantity = 140 where id = (select id from public.colorways where model_id = 'd5000000-0000-0000-0000-000000000011' and position = 0);
update public.colorways set quantity = 80  where id = (select id from public.colorways where model_id = 'd5000000-0000-0000-0000-000000000012' and position = 0);

-- Quantités par taille (la quantité du coloris devient leur somme).
insert into public.colorway_size_quantities (colorway_id, org_id, size, quantity)
select c, 'd1000000-0000-0000-0000-000000000001', s, q
from (values
  -- Veste Hugo (EU)
  ((select id from public.colorways where model_id = 'd5000000-0000-0000-0000-000000000001' and position = 0), array['34','36','38','40','42','44','46','48'], array[10,25,40,45,35,20,10,5]),
  ('d6000000-0000-0000-0000-000000000001'::uuid,        array['34','36','38','40','42','44','46','48'], array[0,15,25,30,25,15,5,0]),
  -- Pantalon Iris (EU)
  ((select id from public.colorways where model_id = 'd5000000-0000-0000-0000-000000000002' and position = 0), array['34','36','38','40','42','44','46','48'], array[12,30,45,50,40,25,12,6]),
  ('d6000000-0000-0000-0000-000000000002'::uuid,        array['34','36','38','40','42','44','46','48'], array[8,20,30,35,30,18,8,4]),
  ('d6000000-0000-0000-0000-000000000003'::uuid,        array['36','38','40','42'], array[10,15,15,10]),
  -- Manteau Alba (alpha)
  ((select id from public.colorways where model_id = 'd5000000-0000-0000-0000-000000000003' and position = 0), array['XS','S','M','L','XL'], array[8,20,30,22,10]),
  -- Chemise Jules (alpha)
  ((select id from public.colorways where model_id = 'd5000000-0000-0000-0000-000000000005' and position = 0), array['XS','S','M','L','XL','XXL'], array[10,35,60,55,30,10]),
  ('d6000000-0000-0000-0000-000000000004'::uuid,        array['S','M','L','XL'], array[20,30,30,15]),
  -- Sneaker Sol (pointures)
  ((select id from public.colorways where model_id = 'd5000000-0000-0000-0000-000000000008' and position = 0), array['36','37','38','39','40','41','42','43','44','45'], array[10,20,35,45,50,50,45,35,20,10]),
  ('d6000000-0000-0000-0000-000000000005'::uuid,        array['38','39','40','41','42','43','44'], array[15,20,25,25,20,15,10]),
  -- Cabas Lina (TU)
  ((select id from public.colorways where model_id = 'd5000000-0000-0000-0000-000000000009' and position = 0), array['TU'], array[350]),
  -- Foulard Mila (TU)
  ((select id from public.colorways where model_id = 'd5000000-0000-0000-0000-00000000000a' and position = 0), array['TU'], array[200]),
  ('d6000000-0000-0000-0000-000000000008'::uuid,        array['TU'], array[150]),
  -- Robe Capucine (grille Enfant)
  ((select id from public.colorways where model_id = 'd5000000-0000-0000-0000-00000000000b' and position = 0), array['2A','4A','6A','8A','10A','12A'], array[15,25,30,30,20,10]),
  ('d6000000-0000-0000-0000-000000000006'::uuid,        array['4A','6A','8A'], array[20,20,20]),
  -- Short Côme (alpha)
  ((select id from public.colorways where model_id = 'd5000000-0000-0000-0000-00000000000c' and position = 0), array['S','M','L','XL'], array[40,70,60,30]),
  -- Costume Arthur (grille Homme tailleur) : quantités à zéro
  ((select id from public.colorways where model_id = 'd5000000-0000-0000-0000-00000000000d' and position = 0), array['46','48','50','52'], array[0,0,0,0]),
  -- Chemise Basile (alpha)
  ((select id from public.colorways where model_id = 'd5000000-0000-0000-0000-00000000000e' and position = 0), array['S','M','L','XL'], array[25,45,40,20]),
  ('d6000000-0000-0000-0000-000000000007'::uuid,        array['S','M','L','XL'], array[15,25,25,10])
) v (c, sizes, qtys)
cross join lateral unnest(v.sizes, v.qtys) as u (s, q);

-- Gradation : écarts propres à certaines tailles.
insert into public.model_size_grades (model_id, org_id, size, grade_pct) values
  ('d5000000-0000-0000-0000-000000000001', 'd1000000-0000-0000-0000-000000000001', '48', 20),
  ('d5000000-0000-0000-0000-000000000001', 'd1000000-0000-0000-0000-000000000001', '34', -14),
  ('d5000000-0000-0000-0000-000000000003', 'd1000000-0000-0000-0000-000000000001', 'XL', 15),
  ('d5000000-0000-0000-0000-00000000000b', 'd1000000-0000-0000-0000-000000000001', '12A', 35);

-- Lignes de coût (fournitures, façon, frais ; par pièce ou forfait).
insert into public.model_costs (model_id, org_id, kind, label, unit_price, quantity, per, position) values
  ('d5000000-0000-0000-0000-000000000001', 'd1000000-0000-0000-0000-000000000001', 'supply', 'Boutons corne', 0.45, 8, 'piece', 0),
  ('d5000000-0000-0000-0000-000000000001', 'd1000000-0000-0000-0000-000000000001', 'supply', 'Fil, étiquettes, cintre', 1.20, 1, 'piece', 1),
  ('d5000000-0000-0000-0000-000000000001', 'd1000000-0000-0000-0000-000000000001', 'labor', 'Façon atelier partenaire', 42, 1, 'piece', 2),
  ('d5000000-0000-0000-0000-000000000001', 'd1000000-0000-0000-0000-000000000001', 'overhead', 'Patronage et gradation', 650, 1, 'model', 3),
  ('d5000000-0000-0000-0000-000000000001', 'd1000000-0000-0000-0000-000000000001', 'overhead', 'Transport', 180, 1, 'model', 4),
  ('d5000000-0000-0000-0000-000000000002', 'd1000000-0000-0000-0000-000000000001', 'supply', 'Fermeture invisible', 0.85, 1, 'piece', 0),
  ('d5000000-0000-0000-0000-000000000002', 'd1000000-0000-0000-0000-000000000001', 'supply', 'Bouton métal', 0.30, 1, 'piece', 1),
  ('d5000000-0000-0000-0000-000000000002', 'd1000000-0000-0000-0000-000000000001', 'labor', 'Façon', 24, 1, 'piece', 2),
  ('d5000000-0000-0000-0000-000000000003', 'd1000000-0000-0000-0000-000000000001', 'supply', 'Boutons recouverts', 0.90, 4, 'piece', 0),
  ('d5000000-0000-0000-0000-000000000003', 'd1000000-0000-0000-0000-000000000001', 'labor', 'Façon manteau', 95, 1, 'piece', 1),
  ('d5000000-0000-0000-0000-000000000003', 'd1000000-0000-0000-0000-000000000001', 'overhead', 'Prototypes et essayages', 1200, 1, 'model', 2),
  ('d5000000-0000-0000-0000-000000000005', 'd1000000-0000-0000-0000-000000000001', 'supply', 'Boutons nacre', 0.25, 9, 'piece', 0),
  ('d5000000-0000-0000-0000-000000000005', 'd1000000-0000-0000-0000-000000000001', 'labor', 'Façon chemise', 16, 1, 'piece', 1),
  ('d5000000-0000-0000-0000-000000000008', 'd1000000-0000-0000-0000-000000000001', 'supply', 'Semelle caoutchouc', 6.50, 1, 'piece', 0),
  ('d5000000-0000-0000-0000-000000000008', 'd1000000-0000-0000-0000-000000000001', 'supply', 'Lacets et œillets', 0.80, 1, 'piece', 1),
  ('d5000000-0000-0000-0000-000000000008', 'd1000000-0000-0000-0000-000000000001', 'labor', 'Montage', 14, 1, 'piece', 2),
  ('d5000000-0000-0000-0000-000000000008', 'd1000000-0000-0000-0000-000000000001', 'overhead', 'Moules de semelle', 2400, 1, 'model', 3),
  ('d5000000-0000-0000-0000-000000000009', 'd1000000-0000-0000-0000-000000000001', 'supply', 'Anses cuir', 4.20, 2, 'piece', 0),
  ('d5000000-0000-0000-0000-000000000009', 'd1000000-0000-0000-0000-000000000001', 'labor', 'Façon maroquinerie', 18, 1, 'piece', 1),
  ('d5000000-0000-0000-0000-00000000000e', 'd1000000-0000-0000-0000-000000000001', 'supply', 'Boutons coco', 0.20, 8, 'piece', 0),
  ('d5000000-0000-0000-0000-00000000000e', 'd1000000-0000-0000-0000-000000000001', 'labor', 'Façon chemise', 15, 1, 'piece', 1);

-- Prix de vente visés : Manteau Alba sous le coefficient minimal (2,8) ; Sneaker Sol sans prix.
insert into public.model_prices (model_id, org_id, target_price) values
  ('d5000000-0000-0000-0000-000000000001', 'd1000000-0000-0000-0000-000000000001', 349),
  ('d5000000-0000-0000-0000-000000000002', 'd1000000-0000-0000-0000-000000000001', 179),
  ('d5000000-0000-0000-0000-000000000003', 'd1000000-0000-0000-0000-000000000001', 520),
  ('d5000000-0000-0000-0000-000000000005', 'd1000000-0000-0000-0000-000000000001', 125),
  ('d5000000-0000-0000-0000-000000000009', 'd1000000-0000-0000-0000-000000000001', 145),
  ('d5000000-0000-0000-0000-00000000000e', 'd1000000-0000-0000-0000-000000000001', 69);

-- Échéances : passées et atteintes, dépassées (notification), à venir, aujourd'hui.
insert into public.model_deadlines (model_id, org_id, stage, due_date, notified_at) values
  ('d5000000-0000-0000-0000-000000000001', 'd1000000-0000-0000-0000-000000000001', 'prototype', current_date - 45, null),
  ('d5000000-0000-0000-0000-000000000001', 'd1000000-0000-0000-0000-000000000001', 'validated', current_date - 25, null),
  ('d5000000-0000-0000-0000-000000000001', 'd1000000-0000-0000-0000-000000000001', 'in_production', current_date - 10, null),
  ('d5000000-0000-0000-0000-000000000001', 'd1000000-0000-0000-0000-000000000001', 'delivered', current_date + 21, null),
  ('d5000000-0000-0000-0000-000000000002', 'd1000000-0000-0000-0000-000000000001', 'validated', current_date - 12, null),
  ('d5000000-0000-0000-0000-000000000002', 'd1000000-0000-0000-0000-000000000001', 'in_production', current_date - 3, null),
  ('d5000000-0000-0000-0000-000000000002', 'd1000000-0000-0000-0000-000000000001', 'delivered', current_date + 40, null),
  ('d5000000-0000-0000-0000-000000000003', 'd1000000-0000-0000-0000-000000000001', 'validated', current_date + 5, null),
  ('d5000000-0000-0000-0000-000000000003', 'd1000000-0000-0000-0000-000000000001', 'in_production', current_date + 30, null),
  ('d5000000-0000-0000-0000-000000000004', 'd1000000-0000-0000-0000-000000000001', 'prototype', current_date - 8, null),
  ('d5000000-0000-0000-0000-000000000005', 'd1000000-0000-0000-0000-000000000001', 'validated', current_date, null),
  ('d5000000-0000-0000-0000-000000000008', 'd1000000-0000-0000-0000-000000000001', 'validated', current_date + 14, null),
  ('d5000000-0000-0000-0000-000000000008', 'd1000000-0000-0000-0000-000000000001', 'delivered', current_date + 120, null),
  ('d5000000-0000-0000-0000-000000000009', 'd1000000-0000-0000-0000-000000000001', 'in_production', current_date + 2, null),
  ('d5000000-0000-0000-0000-00000000000e', 'd1000000-0000-0000-0000-000000000001', 'delivered', current_date + 9, null),
  ('d5000000-0000-0000-0000-000000000012', 'd1000000-0000-0000-0000-000000000001', 'delivered', current_date - 200, null);

-- Réservations des modèles en production (Basile dépasse le stock de lin : manque).
insert into public.stock_reservations (model_id, material_id, org_id, meters, created_at) values
  ('d5000000-0000-0000-0000-000000000001', 'd2000000-0000-0000-0000-000000000010', 'd1000000-0000-0000-0000-000000000001', 386.6, now() - interval '9 days'),
  ('d5000000-0000-0000-0000-000000000001', 'd2000000-0000-0000-0000-000000000014', 'd1000000-0000-0000-0000-000000000001', 229.8, now() - interval '9 days'),
  ('d5000000-0000-0000-0000-000000000001', 'd2000000-0000-0000-0000-000000000013', 'd1000000-0000-0000-0000-000000000001', 466.4, now() - interval '9 days'),
  ('d5000000-0000-0000-0000-000000000001', 'd2000000-0000-0000-0000-000000000019', 'd1000000-0000-0000-0000-000000000001', 182.8, now() - interval '9 days'),
  ('d5000000-0000-0000-0000-00000000000e', 'd2000000-0000-0000-0000-000000000022', 'd1000000-0000-0000-0000-000000000001', 245.7, now() - interval '4 days'),
  ('d5000000-0000-0000-0000-00000000000e', 'd2000000-0000-0000-0000-00000000002a', 'd1000000-0000-0000-0000-000000000001', 141.8, now() - interval '4 days'),
  ('d5000000-0000-0000-0000-00000000000e', 'd2000000-0000-0000-0000-000000000019', 'd1000000-0000-0000-0000-000000000001', 44.7, now() - interval '4 days');

-- Archives : passage à « Livré » (autorisé uniquement par le drapeau de livraison).
select set_config('filyxa.delivering', 'd5000000-0000-0000-0000-000000000010', false);
update public.models set status = 'delivered' where id = 'd5000000-0000-0000-0000-000000000010';
select set_config('filyxa.delivering', 'd5000000-0000-0000-0000-000000000011', false);
update public.models set status = 'delivered' where id = 'd5000000-0000-0000-0000-000000000011';
select set_config('filyxa.delivering', '', false);

-- Maison Verdier (offre Essentiel : pas de Studio avancé) ----------------------------------------

insert into public.materials
  (id, org_id, name, supplier_name, supplier_code, color_name, color_hex, atelier_stock_m, notes, tags, supplier_reference_id, linked_at, created_by, created_at)
values
  ('d2000000-0000-0000-0000-000000000101', 'd1000000-0000-0000-0000-000000000005', 'Sergé laine marine', null, null, null, null, 60, null, '{costumes}',
   (select id from public.supplier_references where code = 'TD-SRG-280'), now() - interval '35 days', 'd0000000-0000-0000-0000-000000000006', now() - interval '35 days'),
  ('d2000000-0000-0000-0000-000000000102', 'd1000000-0000-0000-0000-000000000005', 'Fresco Prince de Galles', null, null, null, null, 40, null, '{costumes}',
   'd3000000-0000-0000-0000-000000000206', now() - interval '30 days', 'd0000000-0000-0000-0000-000000000006', now() - interval '30 days'),
  ('d2000000-0000-0000-0000-000000000103', 'd1000000-0000-0000-0000-000000000005', 'Doublure bemberg', 'Asahi', 'BEM-55', 'Bordeaux', '#6B1E2E', 120, null, '{}',
   null, null, 'd0000000-0000-0000-0000-000000000006', now() - interval '28 days'),
  ('d2000000-0000-0000-0000-000000000104', 'd1000000-0000-0000-0000-000000000005', 'Popeline rayée', 'Thomas Mason', 'TM-ST-120', 'Bleu/blanc', '#8FA9CF', 35, null, '{chemises}',
   null, null, 'd0000000-0000-0000-0000-000000000006', now() - interval '25 days'),
  ('d2000000-0000-0000-0000-000000000105', 'd1000000-0000-0000-0000-000000000005', 'Oxford coton', 'Albini', 'AL-OX-140', 'Blanc', '#FAFAF7', 80, null, '{chemises}',
   null, null, 'd0000000-0000-0000-0000-000000000006', now() - interval '20 days');

insert into public.textile_specs (material_id, composition, weight_gsm, width_cm, weave, care, certifications, uses) values
  ('d2000000-0000-0000-0000-000000000103', '[{"fiber":"CUP","pct":100}]', 65, 140, 'plain', '{hand_wash,dryclean_p}', '{}', '{lining}'),
  ('d2000000-0000-0000-0000-000000000104', '[{"fiber":"CO","pct":100}]', 105, 150, 'plain', '{wash_40,iron_high}', '{}', '{shirt}'),
  ('d2000000-0000-0000-0000-000000000105', '[{"fiber":"CO","pct":100}]', 140, 150, 'dobby', '{wash_40,iron_high}', '{OEKO-TEX}', '{shirt}');

select public.copy_reference_to_material(id, supplier_reference_id)
from public.materials
where org_id = 'd1000000-0000-0000-0000-000000000005' and supplier_reference_id is not null;

insert into public.material_prices (material_id, org_id, price_per_m) values
  ('d2000000-0000-0000-0000-000000000101', 'd1000000-0000-0000-0000-000000000005', 25.00),
  ('d2000000-0000-0000-0000-000000000103', 'd1000000-0000-0000-0000-000000000005', 9.50);

insert into public.collections (id, org_id, name, created_by, created_at) values
  ('d4000000-0000-0000-0000-000000000101', 'd1000000-0000-0000-0000-000000000005', 'Tailleur Hiver', 'd0000000-0000-0000-0000-000000000006', now() - interval '25 days');

insert into public.models (id, org_id, collection_id, name, reference, product_type, created_by, created_at) values
  ('d5000000-0000-0000-0000-000000000101', 'd1000000-0000-0000-0000-000000000005', 'd4000000-0000-0000-0000-000000000101', 'Costume deux pièces', 'MV-01', 'garment', 'd0000000-0000-0000-0000-000000000006', now() - interval '24 days'),
  ('d5000000-0000-0000-0000-000000000102', 'd1000000-0000-0000-0000-000000000005', 'd4000000-0000-0000-0000-000000000101', 'Chemise col italien', 'MV-02', 'garment', 'd0000000-0000-0000-0000-000000000006', now() - interval '20 days');

update public.colorways set name = 'Marine', color_hex = '#2F4A6B', quantity = 40 where id = (select id from public.colorways where model_id = 'd5000000-0000-0000-0000-000000000101' and position = 0);
insert into public.colorways (id, model_id, org_id, name, color_hex, quantity, position) values
  ('d6000000-0000-0000-0000-000000000101', 'd5000000-0000-0000-0000-000000000101', 'd1000000-0000-0000-0000-000000000005', 'Prince de Galles', '#6D6A64', 25, 1);
update public.colorways set quantity = 90 where id = (select id from public.colorways where model_id = 'd5000000-0000-0000-0000-000000000102' and position = 0);

insert into public.model_materials (colorway_id, org_id, material_id, role, consumption, position) values
  ((select id from public.colorways where model_id = 'd5000000-0000-0000-0000-000000000101' and position = 0), 'd1000000-0000-0000-0000-000000000005', 'd2000000-0000-0000-0000-000000000101', 'main', 3.10, 0),
  ((select id from public.colorways where model_id = 'd5000000-0000-0000-0000-000000000101' and position = 0), 'd1000000-0000-0000-0000-000000000005', 'd2000000-0000-0000-0000-000000000103', 'lining', 1.80, 1),
  ('d6000000-0000-0000-0000-000000000101', 'd1000000-0000-0000-0000-000000000005', 'd2000000-0000-0000-0000-000000000102', 'main', 3.10, 0),
  ('d6000000-0000-0000-0000-000000000101', 'd1000000-0000-0000-0000-000000000005', 'd2000000-0000-0000-0000-000000000103', 'lining', 1.80, 1),
  ((select id from public.colorways where model_id = 'd5000000-0000-0000-0000-000000000102' and position = 0), 'd1000000-0000-0000-0000-000000000005', 'd2000000-0000-0000-0000-000000000104', 'main', 1.65, 0);

-- Atelier Volume : 1 500 matières (dont 200 liées) et 80 modèles ----------------------------------

insert into public.materials (id, org_id, name, supplier_name, supplier_code, color_name, color_hex, atelier_stock_m, tags, created_by, created_at)
select
  ('d2100000-0000-0000-0000-' || lpad(to_hex(g), 12, '0'))::uuid,
  'd1000000-0000-0000-0000-000000000006',
  (array['Popeline', 'Sergé', 'Jersey', 'Lin', 'Crêpe', 'Velours', 'Flanelle', 'Gabardine', 'Satin', 'Tweed', 'Denim', 'Gaze', 'Molleton', 'Côte', 'Toile'])[1 + g % 15]
    || ' ' || (array['léger', 'lourd', 'stretch', 'lavé', 'bio', 'recyclé', 'peigné', 'brossé', 'imprimé', 'uni'])[1 + (g / 15) % 10]
    || ' n°' || g,
  (array['Tissage Démo', 'Lanificio Biella', 'Têxteis do Porto', 'Albini', 'Marzotto', 'Dormeuil', null])[1 + g % 7],
  case when g % 7 = 6 then null else 'VOL-' || lpad(g::text, 5, '0') end,
  (array['Blanc', 'Noir', 'Marine', 'Camel', 'Gris', 'Rouge', 'Vert', 'Bleu', 'Rose', 'Jaune', 'Écru', 'Kaki'])[1 + g % 12],
  '#' || upper(lpad(to_hex((g::bigint * 2654435761) % 16777216), 6, '0')),
  case when g % 10 = 0 then null else ((g * 13) % 500)::numeric end,
  case when g % 5 = 0 then array['AH27'] when g % 5 = 1 then array['PE28', 'basiques'] else '{}'::text[] end,
  'd0000000-0000-0000-0000-000000000009',
  now() - (g || ' hours')::interval
from generate_series(1, 1500) g;

insert into public.textile_specs (material_id, composition, weight_gsm, width_cm, weave, care, certifications, uses)
select
  m.id,
  (array[
    '[{"fiber":"CO","pct":100}]', '[{"fiber":"WO","pct":100}]', '[{"fiber":"LI","pct":100}]',
    '[{"fiber":"CO","pct":97},{"fiber":"EL","pct":3}]', '[{"fiber":"PES","pct":100}]',
    '[{"fiber":"WO","pct":62},{"fiber":"PES","pct":38}]', '[{"fiber":"CV","pct":100}]', '[]'
  ])[1 + g % 8]::jsonb,
  case when g % 9 = 0 then null else 60 + (g * 11) % 450 end,
  case when g % 11 = 0 then null else 110 + (g % 8) * 10 end,
  (array['plain', 'twill', 'jersey', 'satin', 'crepe', 'velvet', 'dobby', null])[1 + g % 8],
  '{wash_30,no_bleach}',
  case when g % 6 = 0 then '{GOTS}'::text[] else '{}'::text[] end,
  (array['{shirt}', '{trousers,jacket}', '{dress}', '{knitwear}', '{coat}', '{lining}'])[1 + g % 6]::text[]
from generate_series(1, 1500) g
join public.materials m on m.id = ('d2100000-0000-0000-0000-' || lpad(to_hex(g), 12, '0'))::uuid
where g > 200;

-- Les 200 premières sont liées à des références de Têxteis do Porto.
update public.materials m
   set supplier_reference_id = r.id, linked_at = now(), supplier_name = null, supplier_code = null
  from (select id, row_number() over (order by code) as n from public.supplier_references
        where supplier_org_id = 'd1000000-0000-0000-0000-000000000004') r
 where m.org_id = 'd1000000-0000-0000-0000-000000000006'
   and m.id = ('d2100000-0000-0000-0000-' || lpad(to_hex(r.n), 12, '0'))::uuid
   and r.n <= 200;
select public.copy_reference_to_material(id, supplier_reference_id)
from public.materials
where org_id = 'd1000000-0000-0000-0000-000000000006' and supplier_reference_id is not null;

insert into public.material_prices (material_id, org_id, price_per_m)
select id, org_id, 5 + (abs(hashtext(id::text)) % 6000) / 100.0
from public.materials where org_id = 'd1000000-0000-0000-0000-000000000006';

insert into public.collections (id, org_id, name, created_by, created_at)
select ('d4100000-0000-0000-0000-' || lpad(to_hex(c), 12, '0'))::uuid, 'd1000000-0000-0000-0000-000000000006',
  'Collection ' || c, 'd0000000-0000-0000-0000-000000000009', now() - (c || ' days')::interval
from generate_series(1, 10) c;

insert into public.models (id, org_id, collection_id, name, reference, product_type, status, created_by, created_at)
select ('d5100000-0000-0000-0000-' || lpad(to_hex(n), 12, '0'))::uuid, 'd1000000-0000-0000-0000-000000000006',
  ('d4100000-0000-0000-0000-' || lpad(to_hex(1 + (n - 1) / 8), 12, '0'))::uuid,
  'Modèle ' || n, 'VOL-M' || lpad(n::text, 3, '0'),
  (array['garment', 'garment', 'footwear', 'leather_goods', 'accessory'])[1 + n % 5]::public.product_type,
  (array['idea', 'prototype', 'validated', 'in_production', 'abandoned'])[1 + n % 5]::public.model_status,
  'd0000000-0000-0000-0000-000000000009', now() - (n || ' hours')::interval
from generate_series(1, 80) n;

update public.colorways c set quantity = 50 + (m.n * 17) % 400
  from (select id, row_number() over (order by id) as n from public.models where org_id = 'd1000000-0000-0000-0000-000000000006') m
 where c.model_id = m.id;

insert into public.model_materials (colorway_id, org_id, material_id, role, consumption, position)
select c.id, c.org_id, ('d2100000-0000-0000-0000-' || lpad(to_hex(1 + (row_number() over (order by c.id)) * 17 % 1500), 12, '0'))::uuid,
  'main', 1.2, 0
from public.colorways c where c.org_id = 'd1000000-0000-0000-0000-000000000006';

-- Signalements d'erreur -----------------------------------------------------------------------------

insert into public.error_reports
  (id, reference_id, supplier_org_id, atelier_org_id, material_id, field, observed_value, comment, share_identity,
   status, response, created_by, created_at, resolved_at)
values
  ('d7000000-0000-0000-0000-000000000001', (select id from public.supplier_references where code = 'TD-SRG-280'),
   'd1000000-0000-0000-0000-000000000002', 'd1000000-0000-0000-0000-000000000001', 'd2000000-0000-0000-0000-000000000010',
   'composition', '60 % WO, 40 % PES', 'Étiquette du rouleau reçu le 12/10 différente de la fiche.', true,
   'open', null, 'd0000000-0000-0000-0000-000000000005', now() - interval '2 days', null),
  ('d7000000-0000-0000-0000-000000000002', 'd3000000-0000-0000-0000-000000000102',
   'd1000000-0000-0000-0000-000000000002', 'd1000000-0000-0000-0000-000000000001', 'd2000000-0000-0000-0000-000000000011',
   'weight', '260 g/m²', null, false,
   'open', null, 'd0000000-0000-0000-0000-000000000002', now() - interval '6 hours', null),
  ('d7000000-0000-0000-0000-000000000003', 'd3000000-0000-0000-0000-000000000104',
   'd1000000-0000-0000-0000-000000000002', 'd1000000-0000-0000-0000-000000000001', 'd2000000-0000-0000-0000-000000000012',
   'color', 'Gris anthracite chiné', 'Le coloris tire nettement plus foncé que l''échantillon.', false,
   'fixed', 'Coloris corrigé sur la fiche, merci pour le signalement.', 'd0000000-0000-0000-0000-000000000005', now() - interval '15 days', now() - interval '12 days'),
  ('d7000000-0000-0000-0000-000000000004', 'd3000000-0000-0000-0000-000000000107',
   'd1000000-0000-0000-0000-000000000002', 'd1000000-0000-0000-0000-000000000001', 'd2000000-0000-0000-0000-000000000013',
   'width', '138 cm', null, true,
   'rejected', 'Laize mesurée hors lisières : 140 cm utiles, conforme à la fiche.', 'd0000000-0000-0000-0000-000000000002', now() - interval '20 days', now() - interval '18 days'),
  ('d7000000-0000-0000-0000-000000000005', 'd3000000-0000-0000-0000-000000000201',
   'd1000000-0000-0000-0000-000000000003', 'd1000000-0000-0000-0000-000000000001', 'd2000000-0000-0000-0000-000000000014',
   'care', 'Lavage à 30 °C possible selon nos tests', null, false,
   'open', null, 'd0000000-0000-0000-0000-000000000005', now() - interval '1 day', null),
  ('d7000000-0000-0000-0000-000000000006', (select id from public.supplier_references where code = 'TD-SRG-280'),
   'd1000000-0000-0000-0000-000000000002', 'd1000000-0000-0000-0000-000000000005', 'd2000000-0000-0000-0000-000000000101',
   'availability', 'Annoncé disponible mais livraison sous 6 semaines', null, true,
   'open', null, 'd0000000-0000-0000-0000-000000000006', now() - interval '3 days', null);

-- Notifications historiques (les plus anciennes déjà lues).
insert into public.notifications (user_id, org_id, kind, report_id, material_id, reference_id, data, created_at, read_at)
select mb.user_id, mb.org_id, n.kind, n.report_id, n.material_id, n.reference_id, n.data, n.created_at,
       case when n.read then n.created_at + interval '2 hours' end
from (values
  -- Fournisseurs : nouveaux signalements.
  ('d1000000-0000-0000-0000-000000000002'::uuid, 'report_new', 'd7000000-0000-0000-0000-000000000001'::uuid, null::uuid,
   (select id from public.supplier_references where code = 'TD-SRG-280'),
   '{"code":"TD-SRG-280","name":"Sergé laine froide","field":"composition"}'::jsonb, now() - interval '2 days', false),
  ('d1000000-0000-0000-0000-000000000002'::uuid, 'report_new', 'd7000000-0000-0000-0000-000000000002'::uuid, null::uuid,
   'd3000000-0000-0000-0000-000000000102'::uuid,
   '{"code":"TD-GAB-245","name":"Gabardine coton stretch","field":"weight"}'::jsonb, now() - interval '6 hours', false),
  ('d1000000-0000-0000-0000-000000000002'::uuid, 'report_new', 'd7000000-0000-0000-0000-000000000003'::uuid, null::uuid,
   'd3000000-0000-0000-0000-000000000104'::uuid,
   '{"code":"TD-JRS-180","name":"Jersey coton bio","field":"color"}'::jsonb, now() - interval '15 days', true),
  ('d1000000-0000-0000-0000-000000000002'::uuid, 'report_new', 'd7000000-0000-0000-0000-000000000004'::uuid, null::uuid,
   'd3000000-0000-0000-0000-000000000107'::uuid,
   '{"code":"TD-DBL-075","name":"Doublure cupro","field":"width"}'::jsonb, now() - interval '20 days', true),
  ('d1000000-0000-0000-0000-000000000002'::uuid, 'report_new', 'd7000000-0000-0000-0000-000000000006'::uuid, null::uuid,
   (select id from public.supplier_references where code = 'TD-SRG-280'),
   '{"code":"TD-SRG-280","name":"Sergé laine froide","field":"availability"}'::jsonb, now() - interval '3 days', false),
  ('d1000000-0000-0000-0000-000000000003'::uuid, 'report_new', 'd7000000-0000-0000-0000-000000000005'::uuid, null::uuid,
   'd3000000-0000-0000-0000-000000000201'::uuid,
   '{"code":"LB-7710-GR","name":"Flanella di lana","field":"care"}'::jsonb, now() - interval '1 day', false),
  -- Atelier : réponses des fournisseurs.
  ('d1000000-0000-0000-0000-000000000001'::uuid, 'report_fixed', 'd7000000-0000-0000-0000-000000000003'::uuid,
   'd2000000-0000-0000-0000-000000000012'::uuid, 'd3000000-0000-0000-0000-000000000104'::uuid,
   '{"code":"TD-JRS-180","name":"Jersey bio gris chiné","field":"color","response":"Coloris corrigé sur la fiche, merci pour le signalement."}'::jsonb,
   now() - interval '12 days', true),
  ('d1000000-0000-0000-0000-000000000001'::uuid, 'report_rejected', 'd7000000-0000-0000-0000-000000000004'::uuid,
   'd2000000-0000-0000-0000-000000000013'::uuid, 'd3000000-0000-0000-0000-000000000107'::uuid,
   '{"code":"TD-DBL-075","name":"Doublure cupro gris perle","field":"width","response":"Laize mesurée hors lisières : 140 cm utiles, conforme à la fiche."}'::jsonb,
   now() - interval '18 days', false),
  -- Atelier : ancienne alerte de rupture, déjà lue.
  ('d1000000-0000-0000-0000-000000000001'::uuid, 'stock_out', null::uuid,
   'd2000000-0000-0000-0000-00000000001b'::uuid, 'd3000000-0000-0000-0000-000000000204'::uuid,
   '{"code":"LB-5501-NV","name":"Tweed navy","models":[{"id":"d5000000-0000-0000-0000-000000000003","name":"Manteau cocon Alba"}],"lead_time":10}'::jsonb,
   now() - interval '7 days', true)
) n (org_id, kind, report_id, material_id, reference_id, data, created_at, read)
join public.memberships mb on mb.org_id = n.org_id;

-- Liens publics -------------------------------------------------------------------------------------

insert into public.share_links (org_id, token, scope, target_id, lang, expires_at, revoked_at, created_by, created_at) values
  ('d1000000-0000-0000-0000-000000000001', 'demo-matiere', 'material', 'd2000000-0000-0000-0000-000000000014', 'fr',
   now() + interval '25 days', null, 'd0000000-0000-0000-0000-000000000002', now() - interval '5 days'),
  ('d1000000-0000-0000-0000-000000000001', 'demo-modele', 'model', 'd5000000-0000-0000-0000-000000000001', 'en',
   now() + interval '2 days', null, 'd0000000-0000-0000-0000-000000000005', now() - interval '28 days'),
  ('d1000000-0000-0000-0000-000000000001', 'demo-collection', 'collection', 'd4000000-0000-0000-0000-000000000001', 'it',
   now() + interval '30 days', null, 'd0000000-0000-0000-0000-000000000002', now() - interval '1 hour'),
  ('d1000000-0000-0000-0000-000000000001', 'demo-expire', 'material', 'd2000000-0000-0000-0000-000000000025', 'fr',
   now() - interval '1 day', null, 'd0000000-0000-0000-0000-000000000002', now() - interval '31 days'),
  ('d1000000-0000-0000-0000-000000000001', 'demo-revoque', 'model', 'd5000000-0000-0000-0000-000000000003', 'fr',
   now() + interval '20 days', now() - interval '3 days', 'd0000000-0000-0000-0000-000000000002', now() - interval '10 days');

-- Usage des scans (console super-admin, avertissements de quota) -----------------------------------

insert into public.usage_counters (org_id, month, scans, input_tokens, output_tokens)
select o.org_id, (date_trunc('month', now() at time zone 'utc') - (m || ' months')::interval)::date,
  o.scans[m + 1], o.scans[m + 1] * 3200::bigint, o.scans[m + 1] * 420::bigint
from (values
  ('d1000000-0000-0000-0000-000000000001'::uuid, array[271, 198, 240, 156, 88, 34]),  -- proche du quota (300)
  ('d1000000-0000-0000-0000-000000000005'::uuid, array[1000, 640, 410, 0, 0, 0]),    -- quota atteint
  ('d1000000-0000-0000-0000-000000000006'::uuid, array[512, 1890, 2950, 0, 0, 0])
) o (org_id, scans)
cross join generate_series(0, 5) m
where o.scans[m + 1] > 0;

-- Événements fournisseur : les déclencheurs envoient les notifications du Studio -----------------

-- Stock faible (340 m → 35 m) sur une qualité de la Veste Hugo (en production).
update public.supplier_references set stock_m = 35 where code = 'TD-SRG-280';
-- Rupture, réassort sous 3 semaines (Pantalon Iris, validé).
update public.supplier_references set stock_m = 0 where id = 'd3000000-0000-0000-0000-000000000102';
-- Fiche technique modifiée (Chemise Jules, prototype).
update public.supplier_references set weight_gsm = 150 where id = 'd3000000-0000-0000-0000-000000000103';
-- Référence retirée (Short Côme, validé).
update public.supplier_references set retired_at = now() where id = 'd3000000-0000-0000-0000-000000000109';

-- Échéances dépassées : notification « en retard ».
select public.notify_overdue_deadlines();
