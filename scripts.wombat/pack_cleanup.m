inherits globals;

member obj leader;

trigger creation {
	leader = NULL();
	int nearest = 0x08;
	list mobs;
	getMobsInRange(mobs, getLocation(this), nearest);
	for (int i = 0x00; i < numInList(mobs); i++) {
		obj mob = mobs[i];
		int distance = getDistanceInTiles(getLocation(this), getLocation(mob));
		if (hasObjVar(mob, "packLeader") && (distance < nearest)) {
			leader = mob;
			nearest = distance;
		}
	}
	callback(this, 0x01F4, 0x4C);
	return(0x01);
}

trigger callback(0x4C) {
	if (hasObjVar(this, "isPet")) {
		detachScript(this, "pack_cleanup");
		return(0x01);
	}
	list players;
	getPlayersInRange(players, getLocation(this), 0x0F);
	if ((numInList(players) > 0x00) || (isValid(leader) && hasObjVar(leader, "packLeader") && !hasObjVar(leader, "isPet"))) {
		callback(this, 0x012C, 0x4C);
		return(0x00);
	}
	deleteObject(this);
	return(0x01);
}
