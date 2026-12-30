inherits multistuff;

member int Q5NG;

function int Q4WW(int Q65M, int state) {
	return(0x64 + (Q65M * 0x02) + state);
}

function int Q4X3(obj Q5AK, int state) {
	string Q5N7;
	int myhousetype = getObjVar(Q5AK, "myhousetype");
	int Q5CT = Q4WW(myhousetype, state);
	int Q5NC = recycleMulti(Q5AK, Q5CT);
	if (Q5NC > 0x00) {
		setObjVar(Q5AK, "myhousestate", state);
	}
	return(Q5NC);
}

function int isBanned(obj house, obj guest) {
	if (!hasObjListVar(house, "bans")) {
		return(0x00);
	}
	list banned;
	getObjListVar(banned, house, "bans");
	if (!isInList(banned, guest)) {
		return(0x00);
	}
	return(!Q4X6(house, guest) && !isEditing(guest));
}

function int isWithinAny(list multis, loc place) {
	for (int i = 0x00; i < numInList(multis); i++) {
		obj multi = multis[i];
		if (isWithin(multi, place)) {
			return(0x01);
		}
	}
	return(0x00);
}

function int takesOn(obj house, loc tile) {
	list parts;
	partsAt(parts, tile);
	if (numInList(parts) == 0x00) {
		return(multiAround(tile) == house);
	}
	list here;
	list asked;
	getObjectsInRange(here, tile, 0x01);
	for (int i = 0x00; i < numInList(here); i++) {
		obj it = here[i];
		if (isLockedDown(it)) {
			loc place = getLocation(it);
			if (!isInList(asked, place)) {
				appendToList(asked, place);
				if (multiOf(parts, place) == house) {
					return(0x01);
				}
			}
		}
	}
	return(0x00);
}

function int takesLocked(obj house) {
	list near;
	list others;
	list tiles;
	loc tile;
	int i;
	getObjectsInRange(near, getLocation(house), 0x16);
	for (i = 0x00; i < numInList(near); i++) {
		obj it = near[i];
		obj multi = getMultiSlaveId(it);
		if (multi == NULL()) {
			if (isLockedDown(it)) {
				tile = getLocation(it);
				setZ(tile, 0x00);
				if (!isInList(tiles, tile)) {
					appendToList(tiles, tile);
				}
			}
		} else {
			if ((multi != house) && !isInList(others, multi)) {
				appendToList(others, multi);
			}
		}
	}
	for (i = 0x00; i < numInList(tiles); i++) {
		tile = tiles[i];
		if (isWithin(house, tile) && isWithinAny(others, tile)) {
			if (takesOn(house, tile)) {
				return(0x01);
			}
		}
	}
	return(0x00);
}

function obj Q4X5(int Q65M, loc place) {
	Q5NG = (0x00 - 0x06);
	int Q59C = Q4WW(Q65M, 0x00);
	if (areMobilesInMultiArea(Q59C, place)) {
		Q5NG = (0x00 - 0x09);
		return(NULL());
	}
	obj Q5AK = makeMultiInstCheck(place, Q59C, 0x08, (0x00 - 0x03), Q5NG, 0x00, 0x00, 0x00);
	if (Q5AK != NULL()) {
		setObjVar(Q5AK, "myhousetype", Q65M);
		setObjVar(Q5AK, "myhousestate", 0x00);
		string Q5AS;
		getCurrentTimeStr(Q5AS);
		setObjVar(Q5AK, "creationtime", Q5AS);
		if (takesLocked(Q5AK)) {
			deleteObjectNoFall(Q5AK);
			Q5NG = (0x00 - 0x0A);
			return(NULL());
		}
	}
	return(Q5AK);
}

function int Q4X4(obj Q5AK, int Q5CX) {
	int Q5AR = getObjVar(Q5AK, "myhousestate");
	if (Q5CX != Q5AR) {
		return(Q4X3(Q5AK, Q5CX));
	}
	return(0x00);
}

function int Q4WX(int Q65M) {
	int Q59C = Q4WW(Q65M, 0x00);
	return(getNumInMultiType(Q59C) * 0xC8);
}

function loc Q4X1(int Q65M, loc place) {
	loc Q63N;
	loc Q48Y;
	int Q4XN = Q4WW(Q65M, 0x00);
	if (getMultiExtents(Q4XN, Q63N, Q48Y)) {
		setY(place, getY(place) - getY(Q48Y));
	}
	return(place);
}

function void Q4X0(obj it) {
	setObjVar(it, "multiDelete", 0x01);
	return();
}
