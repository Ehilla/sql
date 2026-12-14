create TABLE guests (
	guest_id integer PRIMARY KEY,
	surname text NOT NULL,
	phone varchar(20) UNIQUE,
	email text
);

create TABLE cafe_tables (
	table_id integer PRIMARY KEY,
	table_number integer UNIQUE,
	reserved boolean NOT NULL,
	zone varchar NOT NULL CHECK (zone in ('зал', 'веранда', 'VIP', 'бар'))
);

create TABLE waiters (
	waiter_id integer PRIMARY KEY,
	waiter_surname text NOT NULL,
	busy boolean NOT NULL
);

create TABLE bookings (
	guest_id integer REFERENCES guests (guest_id),
	table_id integer REFERENCES cafe_tables (table_id),
	booking_time time NOT NULL,
	booking_data date NOT NULL,
    status text NOT NULL CHECK (status in ('пришли', 'подтверждена', 'не подтверждена', 'не пришли')),
	guest_count integer CHECK (guest_count > 0),
	waiter_id integer REFERENCES waiters (waiter_id),
	PRIMARY KEY (guest_id, table_id, booking_time, booking_data)
);

ALTER TABLE bookings ADD COLUMN comment text;
	

