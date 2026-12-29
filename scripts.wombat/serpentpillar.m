inherits multistuff;

member string word;

member loc first;

member loc last;

function int sendAway(obj ship) {
	int z = getZ(getLocation(ship));
	for (int i = 0x00; i < 0x05; i++) {
		loc place = random(getX(first), getX(last)), random(getY(first), getY(last)), z;
		if (moveMultiCheck(ship, place, 0x03) > 0x00) {
			return(0x01);
		}
	}
	return(0x00);
}

function int obeys(obj ship, obj speaker) {
	if (Q4X6(ship, speaker)) {
		return(0x01);
	}
	list aboard;
	getPlayersOnMulti(aboard, ship);
	obj player;
	for (int i = 0x00; i < numInList(aboard); i++) {
		player = aboard[i];
		if (Q4X6(ship, player)) {
			return(0x00);
		}
	}
	return(0x01);
}

trigger speech("*") {
	if (!isPlayer(speaker) || !strContains(arg, word)) {
		return(0x01);
	}
	if (isDead(speaker) && !isManifesting(speaker)) {
		return(0x01);
	}
	if (getDistanceInTiles(getLocation(speaker), getLocation(this)) > 0x0A) {
		return(0x01);
	}
	obj ship = isAnyMultiBelow(getLocation(speaker));
	if (ship == NULL()) {
		return(0x01);
	}
	if (!hasObjVar(ship, "myshiptype") || !obeys(ship, speaker)) {
		return(0x01);
	}
	if (!sendAway(ship)) {
		obj tillerman = getObjVar(ship, "myshiptillerman");
		bark(tillerman, "Ar, I refuse to take that matey through here!");
	}
	return(0x00);
}
