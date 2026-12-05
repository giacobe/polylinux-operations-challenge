#!/bin/sh
set -eu
. "$INSTALL_ROOT/resources.sh"; init_level
incident="INC-$(short incident 8)"
other_incident="INC-$(short other-incident 8)"
[ "$other_incident" != "$incident" ] || other_incident="INC-$(short other-incident-alt 8)"
old_event="EV-$(short old-event 6)"
[ "$old_event" != "$EVENT" ] || old_event='EV-previous'
mkdir -p "$LEVEL_HOME/data/mail/inbox" "$LEVEL_HOME/data/mail/archive"
cat > "$LEVEL_HOME/data/mail/inbox/01-$(short mail-a 6).eml" <<EOF
From: ticketing@harborhall.example
To: ticket-manager@harborhall.example
Date: $currentDate 07:35:00 +0000
Subject: Tonight's ticket list arrived
Message-ID: <$(short msg-a 12)@harborhall.example>

Good morning,

The ticket-list export $SHOW for $ACT at Harbor Hall was delivered for
event $EVENT. Doors are scheduled for $DOORS. This confirms delivery to
the admission server, not that the entrance scanners have loaded it.

-- Ticketing Operations
EOF
cat > "$LEVEL_HOME/data/mail/inbox/02-$(short mail-b 6).eml" <<EOF
From: facilities@harborhall.example
To: ticket-manager@harborhall.example
Date: $currentDate 07:52:00 +0000
Subject: Lobby lighting follow-up for $EVENT
Message-ID: <$(short msg-b 12)@harborhall.example>

The lobby lighting controller restarted overnight. Facilities opened
IT issue $other_incident for that separate problem. The entrance scanners
were not involved.

-- Facilities Desk
EOF
cat > "$LEVEL_HOME/data/mail/inbox/03-$(short mail-c 6).eml" <<EOF
From: rehearsals@harborhall.example
To: ticket-manager@harborhall.example
Date: $currentDate 08:04:00 +0000
Subject: Preview scanner run completed
Message-ID: <$(short msg-c 12)@harborhall.example>

The rehearsal scanner read a sample ticket list for event $EVENT. The
preview is useful for training but does not establish that the production
scanners have tonight's actual admissions.

-- Rehearsal Team
EOF
cat > "$LEVEL_HOME/data/mail/inbox/04-$(short mail-d 6).eml" <<EOF
From: ticket-manager@harborhall.example
To: on-call-it@harborhall.example
Date: $currentDate 08:17:00 +0000
Subject: Entrance scanners still show yesterday's list
Message-ID: <$(short msg-d 12)@harborhall.example>

Hi on-call team,

We are preparing to admit guests for $ACT. The ticketing team says export
$SHOW for event $EVENT reached the admission server, but the production
scanners still display the previous show's list. Doors open at $DOORS.

I reported the scanner problem as IT issue $incident. Please use that
number when you update the ticket desk. Keep the old list available while
you investigate; clearing it would make check-in harder if the new list
is not ready.

-- Mara Chen
Ticket Manager, Harbor Hall
EOF
cat > "$LEVEL_HOME/data/mail/inbox/05-$(short mail-e 6).eml" <<EOF
From: catering@harborhall.example
To: ticket-manager@harborhall.example
Date: $currentDate 08:26:00 +0000
Subject: Staff meal count for $ACT
Message-ID: <$(short msg-e 12)@harborhall.example>

The staff meal count is final for tonight. Catering uses its own roster;
no scanner or admission-server work is needed.

-- Catering Coordinator
EOF
cat > "$LEVEL_HOME/data/mail/inbox/06-$(short mail-f 6).eml" <<EOF
From: ticketing@harborhall.example
To: ticket-manager@harborhall.example
Date: $currentDate 08:41:00 +0000
Subject: Re: Tonight's ticket list arrived
Message-ID: <$(short msg-f 12)@harborhall.example>

We confirm that source export $SHOW has not changed since delivery. That
does not confirm the production scanner import. The on-call team should
continue its investigation for event $EVENT.

-- Ticketing Operations
EOF
cat > "$LEVEL_HOME/data/mail/archive/01-$(short archived-a 6).eml" <<EOF
From: ticket-manager@harborhall.example
To: on-call-it@harborhall.example
Date: $currentDate 06:10:00 +0000
Subject: Closed scanner issue from previous show
Message-ID: <$(short archived-msg-a 12)@harborhall.example>

The scanner issue for event $old_event was resolved after its ticket list
was reloaded. That earlier IT issue was INC-$(short old-incident 8).

-- Ticket Manager
EOF
cat > "$LEVEL_HOME/data/mail/archive/02-$(short archived-b 6).eml" <<EOF
From: finance@harborhall.example
To: ticket-manager@harborhall.example
Date: $currentDate 06:22:00 +0000
Subject: Previous show settlement filed
Message-ID: <$(short archived-msg-b 12)@harborhall.example>

Finance filed the settlement packet for event $old_event. It is separate
from tonight's admission and scanner work.

-- Finance Desk
EOF
cat > "$LEVEL_HOME/data/mail/archive/03-$(short archived-c 6).eml" <<EOF
From: training@harborhall.example
To: ticket-manager@harborhall.example
Date: $currentDate 06:40:00 +0000
Subject: Scanner training notes archived
Message-ID: <$(short archived-msg-c 12)@harborhall.example>

The sample admissions from last week's rehearsal are no longer in use.
Production admission lists are tracked separately.

-- Training Team
EOF
readme "The ticket manager forwarded several emails to IT. Search data/mail/inbox and data/mail/archive for the current production scanner problem affecting event $EVENT and ticket-list export $SHOW. Submit the exact INC- issue number in the manager's message. Preserve case and the hyphen. This stage requires no file changes."
finish_level
