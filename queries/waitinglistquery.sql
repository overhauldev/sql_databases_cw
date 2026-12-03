USE at788;

CREATE TABLE WaitingList (
    gardenerId SMALLINT UNSIGNED NOT NULL,
    siteId TINYINT UNSIGNED NOT NULL,
    addedAt DATETIME NOT NULL,
    preferredSize ENUM('half', 'full', 'either')
        NOT NULL DEFAULT 'either',
    notes VARCHAR(200),

    PRIMARY KEY (gardenerId, siteId),

    CONSTRAINT fk_wl_gardener
        FOREIGN KEY (gardenerId)
        REFERENCES Gardener (gardenerId)
        ON DELETE CASCADE,

    CONSTRAINT fk_wl_site
        FOREIGN KEY (siteId)
        REFERENCES Site (siteId)
        ON DELETE RESTRICT
);