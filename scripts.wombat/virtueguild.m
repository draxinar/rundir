inherits guildbase;

trigger message("checkGuildRequirements") {
	setObjVar(this, "metGuildRequirements", !isMurderer(this));
	return(0x01);
}

function void removedFromSpecialGuild() {
	obj Q5RU = getItemAtSlot(this, 0x02);
	if (Q5RU != NULL()) {
		list args;
		message(Q5RU, "destroyVirtueShield", args);
	}
	setDefaultReturn(0x01);
	detachScript(this, Q4RU(Q4RR()));
	return();
}

trigger message("removedFromGuild") {
	removedFromSpecialGuild();
	return(0x01);
}

trigger message("removedFromSpecialGuild") {
	removedFromSpecialGuild();
	return(0x01);
}

trigger message("addedToSpecialGuild") {
	setObjVar(this"displayGuildAbbr", 0x01);
	return(0x01);
}

trigger murdercountchanged {
	if (isMurderer(this)) {
		systemMessage(this, "Murderers aren't allowed in your guild.");
		Q5MP(this);
	}
	return(0x01);
}
