UPDATE bibliographies SET verbose_entry = REPLACE(verbose_entry, '<p>', '') WHERE bibliography LIKE '%%';
UPDATE bibliographies SET verbose_entry = REPLACE(verbose_entry, '</p>', '') WHERE bibliography LIKE '%%';
