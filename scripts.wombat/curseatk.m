inherits spelskil;

member int Q688;

member int Q472;

member int equipped;

trigger equip {
	list Q57J = 0x0F4F, 0x0F50, 0x13B1, 0x13B2, 0x13FC, 0x13FD;
	int weapon = getObjType(this);
	Q472 = 0xC8;
	for (int Q624 = 0x00; Q624 < numInList(Q57J); Q624++) {
		int Q4GB = Q57J[Q624];
		if (Q4GB == weapon) {
			Q688 = 0x01;
		}
	}
	int mod;
	if (Q688 == 0x01) {
		mod = modifySkillMod(equippedon, 0x1F, (0x00 - Q472));
	} else {
		mod = modifySkillMod(equippedon, 0x1B, (0x00 - Q472));
	}
	equipped = 0x01;
	return(0x01);
}

trigger unequip {
	Q472 = 0xC8;
	int skill = 0x1B;
	if (Q688 == 0x01) {
		skill = 0x1F;
	}
	if (equipped) {
		int mod = modifySkillMod(unequippedfrom, skill, Q472);
	} else {
		addSkillLevel(unequippedfrom, skill, Q472);
	}
	equipped = 0x00;
	return(0x01);
}
