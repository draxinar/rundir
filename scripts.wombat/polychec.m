inherits spelskil;

member int Q4MY;

trigger callback(0x71) {
	// FIXED: a shape that has begun since the end of the last one needs this script
	if (hasObjVar(this, "oldBodyType")) {
		return(0x01);
	}
	detachScript(this, "polychec");
	return(0x01);
}

function void Q5ME(obj it) {
	// FIXED: a shape that has begun since the end of the last one ends too
	if (Q4MY && (!hasObjVar(it, "oldBodyType"))) {
		return();
	}
	int Q51J;
	list Q5FK;
	string Q53Y;
	int Q5JI;
	int objSlot;
	if (hasObjVar(it, "oldBodyType")) {
		setType(it, getObjVar(it, "oldBodyType"));
		removeObjVar(it, "oldBodyType");
	}
	if (hasObjVar(it, "oldHue")) {
		setHue(it, getObjVar(it, "oldHue"));
		removeObjVar(it, "oldHue");
	}
	if (hasObjListVar(it, "notMyItems")) {
		getObjListVar(Q5FK, it, "notMyItems");
		removeObjVar(it, "notMyItems");
	}
	Q5JI = numInList(Q5FK);
	for (int x = 0x00; x < Q5JI; x++) {
		// FIXED: what the caster has given away stays as it is, and what finds its place taken goes to the backpack
		if ((containedBy(Q5FK[x]) == it) && hasObjVar(Q5FK[x], "objSlot")) {
			objSlot = getObjVar(Q5FK[x], "objSlot");
			removeObjVar(Q5FK[x], "objSlot");
			if (!equipObj(Q5FK[x], it, objSlot)) {
				Q51J = toMobile(Q5FK[x], it);
			}
		}
	}
	shortcallback(it, 0x01, 0x71);
	Q4MY = 0x01;
	return();
}

trigger death {
	Q5ME(this);
	return(0x01);
}

trigger callback(0x14) {
	Q5ME(this);
	return(0x00);
}
