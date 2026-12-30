inherits housestuff;

function int heeds(obj house, obj speaker) {
	if (!Q4X6(house, speaker)) {
		return(0x00);
	}
	obj here = multiAround(getLocation(speaker));
	if ((here == house) || (Q4S1(here) < 0x00)) {
		return(0x01);
	}
	return(!Q4X6(here, speaker));
}

trigger speech("*i wish to lock this down*") {
	obj multi = getMultiSlaveId(this);
	if (!heeds(multi, speaker)) {
		return(0x01);
	}
	systemMessage(speaker, "Lock what down?");
	setObjVar(this, "cmdSpeaker", speaker);
	setObjVar(this, "cmdAction", 0x01);
	targetObj(speaker, this);
	return(0x00);
}

trigger speech("*i wish to release this*") {
	obj multi = getMultiSlaveId(this);
	if (!heeds(multi, speaker)) {
		return(0x01);
	}
	systemMessage(speaker, "Choose the item you wish to release");
	setObjVar(this, "cmdSpeaker", speaker);
	setObjVar(this, "cmdAction", 0x02);
	targetObj(speaker, this);
	return(0x00);
}

trigger speech("*i wish to secure this*") {
	obj multi = getMultiSlaveId(this);
	if (!heeds(multi, speaker)) {
		return(0x01);
	}
	systemMessage(speaker, "Choose the item you wish to secure");
	setObjVar(this, "cmdSpeaker", speaker);
	setObjVar(this, "cmdAction", 0x03);
	targetObj(speaker, this);
	return(0x00);
}

trigger speech("*i wish to unsecure this*") {
	obj multi = getMultiSlaveId(this);
	if (!heeds(multi, speaker)) {
		return(0x01);
	}
	systemMessage(speaker, "Choose the item you wish to unsecure");
	setObjVar(this, "cmdSpeaker", speaker);
	setObjVar(this, "cmdAction", 0x04);
	targetObj(speaker, this);
	return(0x00);
}

trigger speech("*i ban thee*") {
	obj multi = getMultiSlaveId(this);
	if (!heeds(multi, speaker)) {
		return(0x01);
	}
	systemMessage(speaker, "Target the individual to ban from this house.");
	setObjVar(this, "cmdSpeaker", speaker);
	setObjVar(this, "cmdAction", 0x07);
	targetObj(speaker, this);
	return(0x00);
}

trigger speech("*remove thyself*") {
	obj multi = getMultiSlaveId(this);
	if (!heeds(multi, speaker)) {
		return(0x01);
	}
	systemMessage(speaker, "Target the individual to eject from this house.");
	setObjVar(this, "cmdSpeaker", speaker);
	setObjVar(this, "cmdAction", 0x08);
	targetObj(speaker, this);
	return(0x00);
}

trigger speech("*i wish to place a trash barrel*") {
	obj multi = getMultiSlaveId(this);
	if (!heeds(multi, speaker)) {
		return(0x01);
	}
	loc place = getLocation(speaker);
	if (multiUnder(place) != multi) {
		systemMessage(speaker, "You must be in your house to do this.");
		return(0x00);
	}
	if (hasObjVar(multi, "trashBarrel")) {
		if (isValid(getObjVar(multi, "trashBarrel"))) {
			systemMessage(speaker, "You already have a trash barrel!");
			return(0x00);
		}
	}
	if (isAtDoorOrSteps(place)) {
		systemMessage(speaker, "You cannot place a trash barrel near a door or near steps.");
		return(0x00);
	}
	obj barrel = createNoResObjectAt(0x0E77, place);
	attachScript(barrel, "trashbarrel");
	setObjVar(multi, "trashBarrel", barrel);
	systemMessage(speaker, "You have a new trash barrel.  Three minutes after you put something in the barrel, the trash will be emptied.  Be forewarned, this is permanent!");
	return(0x00);
}

function string objection(obj it, string never) {
	obj top = getTopmostContainer(it);
	if (isMultiComp(it) || isMobile(it) || (getObjType(it) == 0x2006) || ((top != NULL()) && isMobile(top))) {
		return(never);
	}
	obj box = containedBy(it);
	if ((box != NULL()) && !hasScript(box, "lockdown")) {
		return("You must lockdown the container first!");
	}
	if (isNear(getLocation(it), 0x20000000)) {
		return("You cannot lock this down near a door!");
	}
	if (isNear(getLocation(it), 0x0400)) {
		return("You cannot lock down an item near stairs or steps.");
	}
	return("");
}

function int holdsLocked(obj box) {
	list inside;
	getContents(inside, box);
	for (int i = 0x00; i < numInList(inside); i++) {
		if (hasScript(inside[i], "lockdown")) {
			return(0x01);
		}
	}
	return(0x00);
}

function int putOut(obj guest) {
	loc front = getLocation(this);
	setY(front, getY(front) + 0x03);
	loc place;
	int i;
	int z;
	for (int away = 0x00; away < 0x10; away++) {
		for (int dir = 0x00; dir < 0x08; dir++) {
			place = front;
			for (i = 0x00; i < away; i++) {
				moveDir(place, dir);
			}
			if (isInMap(place) && (multiAround(place) == NULL())) {
				z = findGoodZ(place, getZ(front) - 0x10, getZ(front) + 0x10, getHeight(guest), 0x01);
				if (z != (0x00 - 0x80)) {
					setZ(place, z);
					return(teleport(guest, place));
				}
			}
		}
	}
	return(0x00);
}

trigger targetobj {
	if (!hasObjVar(this, "cmdAction")) {
		return(0x01);
	}
	obj speaker = getObjVar(this, "cmdSpeaker");
	if (user != speaker) {
		return(0x01);
	}
	int action = getObjVar(this, "cmdAction");
	removeObjVar(this, "cmdAction");
	removeObjVar(this, "cmdSpeaker");
	obj multi = getMultiSlaveId(this);
	if (!Q4X6(multi, speaker)) {
		systemMessage(speaker, "You must be in your house to do this.");
		return(0x01);
	}
	if (usedon == NULL()) {
		return(0x01);
	}
	loc place = getLocation(usedon);
	int inside = multiAround(place) == multi;
	if (!inside) {
		if ((action == 0x01) || (action == 0x03)) {
			systemMessage(speaker, "You can only lock down an object in a house!");
			return(0x01);
		}
		if (((action == 0x02) || (action == 0x04)) && (multiAround(place) != NULL())) {
			systemMessage(speaker, "You must be in a house you own!");
			return(0x01);
		}
		if ((action == 0x08) && isPlayer(usedon)) {
			systemMessage(speaker, "You may not eject someone who is not in your house!");
			return(0x01);
		}
	}
	string text;
	if (action == 0x01) {
		if (hasScript(usedon, "lockdown")) {
			systemMessage(speaker, "This is already locked down!");
			return(0x01);
		}
		text = objection(usedon, "You cannot lock that down!");
		if (text != "") {
			systemMessage(speaker, text);
			return(0x01);
		}
		removeObjVar(usedon, "securedBy");
		attachScript(usedon, "lockdown");
		systemMessage(speaker, "Locked down!");
		return(0x01);
	}
	if ((action == 0x02) && holdsLocked(usedon)) {
		systemMessage(speaker, "This container has locked down items in it.  Release them first.");
		return(0x01);
	}
	if (action == 0x02) {
		if (hasObjVar(usedon, "securedBy")) {
			detachScript(usedon, "lockdown");
			removeObjVar(usedon, "securedBy");
			bark(usedon, "(no longer secure)");
		} else {
			if (hasScript(usedon, "lockdown")) {
				detachScript(usedon, "lockdown");
				bark(usedon, "(no longer locked down)");
			} else {
				systemMessage(speaker, "This isn't locked down...");
			}
		}
		return(0x01);
	}
	if (action == 0x03) {
		if (isSecure(usedon)) {
			systemMessage(speaker, "This is already secure!");
			return(0x01);
		}
		text = objection(usedon, "You may not secure this container!");
		if (text != "") {
			systemMessage(speaker, text);
			return(0x01);
		}
		attachScript(usedon, "lockdown");
		setObjVar(usedon, "securedBy", speaker);
		systemMessage(speaker, "Secure!");
		return(0x01);
	}
	if (action == 0x04) {
		if (hasObjVar(usedon, "securedBy")) {
			removeObjVar(usedon, "securedBy");
			bark(usedon, "(no longer secure)");
		} else {
			systemMessage(speaker, "This isn't secure...");
		}
		return(0x01);
	}
	if (action == 0x07) {
		if (!isPlayer(usedon)) {
			systemMessage(speaker, "You cannot eject that from the house!");
			return(0x01);
		}
		if (inside) {
			if (!putOut(usedon)) {
				systemMessage(speaker, "You cannot eject this person!");
				return(0x01);
			}
		}
		list banned;
		if (hasObjListVar(multi, "bannedPlayers")) {
			getObjListVar(banned, multi, "bannedPlayers");
		}
		if (isInList(banned, usedon)) {
			systemMessage(speaker, "This person is already banned!");
			return(0x01);
		}
		appendToList(banned, usedon);
		setObjVar(multi, "bannedPlayers", banned);
		string name = getName(usedon);
		string msg = name;
		concat(msg, " has been banned from this house.");
		systemMessage(speaker, msg);
		systemMessage(usedon, "You have been banned from this house.");
		return(0x01);
	}
	if (action == 0x08) {
		if (!isPlayer(usedon)) {
			systemMessage(speaker, "You cannot eject that from the house!");
			return(0x01);
		}
		if (!putOut(usedon)) {
			systemMessage(speaker, "You cannot eject this person!");
			return(0x01);
		}
		string name = getName(usedon);
		string msg = name;
		concat(msg, " has been ejected from this house.");
		systemMessage(speaker, msg);
		systemMessage(usedon, "You have been ejected from this house. If you persist in entering, you may be banned from the house.");
		return(0x01);
	}
	return(0x01);
}
