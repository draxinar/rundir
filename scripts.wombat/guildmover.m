inherits multistuff;

function int fits(obj stone, obj house, obj user) {
	if (house == NULL()) {
		return(0x00);
	}
	if (Q4ST(house) >= 0x00) {
		return(0x00);
	}
	if (Q58Q(house) && (Q58M(house) != stone)) {
		return(0x00);
	}
	return(Q593(house, user));
}

trigger use {
	obj stone = getObjVar(this, "guildstone");
	if (!isValid(stone)) {
		systemMessage(user, "This teleporting object cannot determine what guildstone to teleport");
		return(0x00);
	}
	obj house = isAnyMultiBelow(getLocation(user));
	if (!fits(stone, house, user)) {
		systemMessage(user, "Invalid location. Guildstones may only be placed in a house that you own and which has no other guildstones in it.");
		return(0x00);
	}
	if (isAtDoorOrSteps(getLocation(user))) {
		systemMessage(user, "You cannot place the guild stone close to the front door.");
		return(0x00);
	}
	list args = user, house;
	message(stone, "moveHere", args);
	return(0x00);
}

trigger destroyed {
	obj stone = getObjVar(this, "guildstone");
	list args;
	message(stone, "moverGone", args);
	return(0x01);
}
