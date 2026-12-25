inherits globals;

member int taken;

trigger creation {
	callback(this, 0x01F4, 0x4C);
	return(0x01);
}

trigger wasgotten {
	taken = 0x01;
	return(0x01);
}

trigger callback(0x4C) {
	if (taken || hasObjVar(this, "isPet")) {
		detachScript(this, "poi_cleanup");
		return(0x01);
	}
	list Q5J1;
	getPlayersInRange(Q5J1, getLocation(this), 0x0F);
	if (numInList(Q5J1) > 0x00) {
		callback(this, 0x012C, 0x4C);
		return(0x00);
	}
	deleteObject(this);
	return(0x01);
}

trigger enterrange(0x05) {
	if (!isPlayer(target)) {
		return(0x01);
	}
	callback(this, 0x012C, 0x4C);
	return(0x01);
}
