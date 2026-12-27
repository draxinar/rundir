trigger enterrange(0x00) {
	if (isPlayer(target) && !isDead(target)) {
		list args = target, this;
		message(this, "triggerTrap", args);
	}
	return(0x01);
}

trigger enterrange(0x03) {
	if (isPlayer(target) && (getSkillLevel(target, 0x0E) >= 0x50)) {
		barkTo(this, target, "trap here");
	}
	return(0x01);
}

trigger message("trapFound") {
	setType(this, 0x1122);
	callback(this, 0x1E, 0x24);
	return(0x01);
}

trigger message("triggerTrap") {
	setType(this, 0x1122);
	shortcallback(this, 0x04, 0x25);
	return(0x01);
}

trigger message("removeTrap") {
	shortcallback(this, 0x04, 0x25);
	return(0x01);
}

trigger callback(0x24) {
	setType(this, 0x01);
	return(0x01);
}

trigger callback(0x25) {
	deleteObject(this);
	return(0x00);
}
