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
From: records@$DOMAIN
To: operations-lead@$DOMAIN
Date: $currentDate 07:35:00 +0000
Subject: Current $LIST_LABEL arrived
Message-ID: <$(short msg-a 12)@$DOMAIN>

Good morning,

The $LIST_LABEL export $SHOW for $ACT at $ORG was delivered for
event $EVENT. $SCHEDULE_LABEL at $DOORS. This confirms delivery to
the service server, not that the $TERMINAL_LABEL devices have loaded it.

-- $SOURCE_TEAM
EOF
cat > "$LEVEL_HOME/data/mail/inbox/02-$(short mail-b 6).eml" <<EOF
From: facilities@$DOMAIN
To: operations-lead@$DOMAIN
Date: $currentDate 07:52:00 +0000
Subject: $SIDE_ISSUE follow-up for $EVENT
Message-ID: <$(short msg-b 12)@$DOMAIN>

Facilities opened IT issue $other_incident for the separate $SIDE_ISSUE
problem. The production $TERMINAL_LABEL devices were not involved.

-- Facilities Desk
EOF
cat > "$LEVEL_HOME/data/mail/inbox/03-$(short mail-c 6).eml" <<EOF
From: training@$DOMAIN
To: operations-lead@$DOMAIN
Date: $currentDate 08:04:00 +0000
Subject: $PREVIEW_LABEL station run completed
Message-ID: <$(short msg-c 12)@$DOMAIN>

The $PREVIEW_LABEL station read a sample $LIST_LABEL for event $EVENT. This
run is useful for training but does not establish that production stations
have the current records.

-- Training Team
EOF
cat > "$LEVEL_HOME/data/mail/inbox/04-$(short mail-d 6).eml" <<EOF
From: operations-lead@$DOMAIN
To: on-call-it@$DOMAIN
Date: $currentDate 08:17:00 +0000
Subject: Production stations still show previous list
Message-ID: <$(short msg-d 12)@$DOMAIN>

Hi on-call team,

We are preparing for $ACT at $ORG. $SOURCE_TEAM says $LIST_LABEL export
$SHOW for event $EVENT reached the service server, but the production
$TERMINAL_LABEL devices still display the previous activity's list.
$SCHEDULE_LABEL at $DOORS.

I reported the station problem as IT issue $incident. Please use that
number when you update the operations desk. Keep the old list available
while you investigate so staff can check what the stations displayed.

-- Mara Chen
$LEAD_ROLE, $ORG
EOF
cat > "$LEVEL_HOME/data/mail/inbox/05-$(short mail-e 6).eml" <<EOF
From: scheduling@$DOMAIN
To: operations-lead@$DOMAIN
Date: $currentDate 08:26:00 +0000
Subject: Staff schedule for $ACT
Message-ID: <$(short msg-e 12)@$DOMAIN>

The staff schedule is final for $ACT. Scheduling uses its own roster;
no station or service-server work is needed.

-- Scheduling Coordinator
EOF
cat > "$LEVEL_HOME/data/mail/inbox/06-$(short mail-f 6).eml" <<EOF
From: records@$DOMAIN
To: operations-lead@$DOMAIN
Date: $currentDate 08:41:00 +0000
Subject: Re: Current $LIST_LABEL arrived
Message-ID: <$(short msg-f 12)@$DOMAIN>

We confirm that source export $SHOW has not changed since delivery. That
does not confirm the production station import. The on-call team should
continue its investigation for event $EVENT.

-- $SOURCE_TEAM
EOF
cat > "$LEVEL_HOME/data/mail/archive/01-$(short archived-a 6).eml" <<EOF
From: operations-lead@$DOMAIN
To: on-call-it@$DOMAIN
Date: $currentDate 06:10:00 +0000
Subject: Closed station issue from previous activity
Message-ID: <$(short archived-msg-a 12)@$DOMAIN>

The station issue for event $old_event was resolved after its $LIST_LABEL
was reloaded. That earlier IT issue was INC-$(short old-incident 8).

-- $LEAD_ROLE
EOF
cat > "$LEVEL_HOME/data/mail/archive/02-$(short archived-b 6).eml" <<EOF
From: finance@$DOMAIN
To: operations-lead@$DOMAIN
Date: $currentDate 06:22:00 +0000
Subject: Previous activity settlement filed
Message-ID: <$(short archived-msg-b 12)@$DOMAIN>

Finance filed the settlement packet for event $old_event. It is separate
from the current list and station work.

-- Finance Desk
EOF
cat > "$LEVEL_HOME/data/mail/archive/03-$(short archived-c 6).eml" <<EOF
From: training@$DOMAIN
To: operations-lead@$DOMAIN
Date: $currentDate 06:40:00 +0000
Subject: Station training notes archived
Message-ID: <$(short archived-msg-c 12)@$DOMAIN>

The sample records from last week's $PREVIEW_LABEL run are no longer in use.
Production $LIST_LABEL exports are tracked separately.

-- Training Team
EOF
readme "The $LEAD_ROLE forwarded several emails to IT. Search data/mail/inbox and data/mail/archive for the current production station problem affecting event $EVENT and $LIST_LABEL export $SHOW. Submit the exact INC- issue number in the lead's message. Preserve case and the hyphen. This stage requires no file changes."
finish_level
