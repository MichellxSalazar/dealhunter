insert into public.stores (name, type, address_or_url) values
  ('Amazon',        'digital', 'https://www.amazon.com'),
  ('Mercado Libre', 'digital', 'https://www.mercadolibre.com'),
  ('AliExpress',    'digital', 'https://www.aliexpress.com'),
  ('Supermaxi',     'fisica',  'Av. Principal, Guayaquil'),
  ('Tuti',          'fisica',  'Av. Central, Guayaquil'),
  ('Etafashion',    'fisica',  'Mall del Sol, Guayaquil');

insert into public.categories (name, icon) values
  ('Tecnología',   'devices'),
  ('Hogar',        'home'),
  ('Moda',         'checkroom'),
  ('Alimentos',    'restaurant'),
  ('Deportes',     'sports_soccer'),
  ('Videojuegos',  'sports_esports');