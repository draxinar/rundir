inherits housestuff;

function int isSecureFrom(obj it, obj user) {
	while (it != NULL()) {
		if (hasObjVar(it, "securedBy")) {
			obj house = multiAround(getLocation(it));
			return((house != NULL()) && !Q4X6(house, user) && !isEditing(user));
		}
		it = containedBy(it);
	}
	return(0x00);
}

function int refuses(obj it, obj user) {
	if (isSecureFrom(it, user)) {
		systemMessage(user, "That is secure.");
		return(0x01);
	}
	return(0x00);
}

function int isHeld() {
	obj top = getTopmostContainer(this);
	if ((top != NULL()) && isMobile(top)) {
		return(0x00);
	}
	return(multiAround(getLocation(this)) != NULL());
}

function int isChangedByUse() {
	int water;
	int found = getResource(water, this, "water", 0x03, 0x00);
	if ((water > 0x00) || (getObjectFlags(this, 0x0800) != 0x00)) {
		return(0x01);
	}
	if (hasObjVar(this, "I_am_food") || hasObjVar(this, "charges") || hasObjVar(this, "usesLeft")) {
		return(0x01);
	}
	list kinds = 0x0A0F, 0x0A12, 0x0A1E, 0x0A55, 0x0A56, 0x0A57, 0x0A58, 0x0A59, 0x0DE0, 0x0EFF, 0x0F06, 0x0F07, 0x0F08, 0x0F09, 0x0F0A, 0x0F0B, 0x0F0C, 0x0F0D, 0x1011, 0x1022, 0x1023, 0x1024, 0x1025, 0x1039, 0x103A, 0x103D, 0x103F, 0x1042, 0x1046, 0x1420, 0x1421, 0x14EF, 0x14F0, 0x14F1, 0x14F2, 0x14FD, 0x14FE, 0x1769, 0x176A, 0x176B;
	return(isInList(kinds, getObjType(this)));
}

function int isKept(obj user) {
	if (isChangedByUse() && isHeld()) {
		systemMessage(user, "That is locked down.");
		return(0x01);
	}
	return(0x00);
}

trigger use {
	if (isKept(user)) {
		return(0x00);
	}
	return(!refuses(this, user));
}

trigger targetobj {
	return(!isKept(user));
}

trigger targetloc {
	return(!isKept(user));
}

trigger objaccess(0x04) {
	return(!refuses(usedon, user));
}

trigger objaccess(0x08) {
	return(!refuses(usedon, user));
}

trigger give {
	return(!refuses(this, giver));
}

trigger message("mayReach") {
	obj it = args[0x00];
	obj visitor = args[0x01];
	return(!refuses(it, visitor));
}

trigger wasgotten {
	if (hasScript(this, "lockdown") && !isHeld()) {
		removeObjVar(this, "securedBy");
		shortCallback(this, 0x00, 0x6C);
		return(0x01);
	}
	systemMessage(getter, "That is locked down.");
	return(0x00);
}

trigger callback(0x6C) {
	detachScript(this, "lockdown");
	return(0x00);
}

trigger decay {
	return(multiAround(getLocation(this)) == NULL());
}
