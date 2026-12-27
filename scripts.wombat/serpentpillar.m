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

trigger speech("*") {
	if (!isPlayer(speaker) || !strContains(arg, word)) {
		return(0x01);
	}
	if (getDistanceInTiles(getLocation(speaker), getLocation(this)) > 0x0A) {
		return(0x01);
	}
	obj ship = isAnyMultiBelow(getLocation(speaker));
	if (ship == NULL()) {
		return(0x01);
	}
	if (!hasObjVar(ship, "myshiptype")) {
		return(0x01);
	}
	if (!sendAway(ship)) {
		obj tillerman = getObjVar(ship, "myshiptillerman");
		bark(tillerman, "Ar, I refuse to take that matey through here!");
	}
	return(0x00);
}
