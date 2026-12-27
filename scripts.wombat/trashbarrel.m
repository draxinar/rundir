inherits lockdown;

function void empty() {
	if (numInContainer(this) > 0x00) {
		bark(this, "Emptying the trashcan!");
		destroyContents(this);
	}
	return();
}

trigger creation {
	detachScript(this, "3703");
	setHue(this, 0x03B2);
	setObjVar(this, "lookAtText", "a trash barrel");
	setObjVar(this, "chopable", 0x01);
	return(0x00);
}

trigger give {
	if ((numInContainer(this) > 0x63) || (getWeight(this) > 0x012C)) {
		removeCallback(this, 0x24);
		empty();
		deleteObject(givenobj);
		return(0x00);
	}
	callback(this, 0xB4, 0x24);
	return(0x01);
}

trigger callback(0x24) {
	empty();
	return(0x00);
}
