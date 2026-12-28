trigger creation {
	if (isInArea("zoo_moonglow", getLocation(this), 0x00)) {
		setLoiterMode(this, 0x01);
		setBehavior(this, 0x02);
		removeObjVar(this, "petCanTame");
	}
	return(0x01);
}
