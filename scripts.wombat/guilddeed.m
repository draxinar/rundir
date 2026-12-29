inherits housestuff;

function obj home(obj user, loc place) {
	obj house = isAnyMultiBelow(place);
	if (house == NULL()) {
		barkTo(user, user, "You can only place a guildstone in a house or on a ship.");
		return(NULL());
	}
	if (!Q593(house, user)) {
		barkTo(user, user, "You can only place a guildstone in a house or ship you own!");
		return(NULL());
	}
	if (Q58Q(house)) {
		barkTo(user, user, "Only one guildstone may reside in a given house or ship.");
		return(NULL());
	}
	return(house);
}

trigger creation {

member loc Q55H = 0x00, 0x00, (0x00 - 0x50);
	setObjVar(this, "lookAtText", "a guild deed");
	return(0x01);
}

trigger use {

member obj Q4QV = user;

member obj myHome;

member loc Q4UM = getLocation(Q4QV);
	if (hasObjVar(Q4QV, "guildstoneId")) {
		barkTo(Q4QV, Q4QV, "You must resign from your current guild before founding another!");
		return(0x00);
	}
	myHome = home(Q4QV, Q4UM);
	if (myHome == NULL()) {
		return(0x00);
	}
	systemMessage(Q4QV, "Enter the name of your new guild:");
	textEntry(this, Q4QV, 0x1B, 0x00, "");
	return(0x00);
}

trigger textentry(0x1B) {
	if (isObscene(text)) {
		barkTo(Q4QV, Q4QV, "That name is not permissible.");
		return(0x00);
	}
	if (button != 0x00) {
		list Q53D = text, 0x01;
		multiMessageToLoc(Q55H, "requestChangeName", Q53D);
		return(0x00);
	}
	barkTo(Q4QV, Q4QV, "Placement of guildstone cancelled.");
	return(0x00);
}

trigger message("cannotChangeName") {
	barkTo(Q4QV, Q4QV, "There is already a guild with that name on this shard.");
	return(0x01);
}

trigger message("canChangeName") {
	string name = args[0x00];
	myHome = home(Q4QV, Q4UM);
	if (myHome == NULL()) {
		return(0x00);
	}
	string Q58D = "A new guild hath been founded, to be called " + name + "!";
	barkTo(Q4QV, Q4QV, Q58D);
	obj guild = createNoResObjectAt(0x0ED5, Q4UM);
	Q58I(myHome, guild);
	setObjVar(guild, "guildName", name);
	setObjVar(guild, "lookAtText", "The Guildstone for " + name);
	Q4X0(guild);
	setObjVar(guild, "myHome", myHome);
	attachScript(guild, "guildstone");
	deleteObject(this);
	return(0x01);
}
