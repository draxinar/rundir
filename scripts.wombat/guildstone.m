inherits guildbase;

forward void open(obj user, int id, int page);

forward void takeMover();

member list members;

member list names;

member list titles;

member list lords;

member list candidates;

member list candidateNames;

member list accepted;

member list others;

member list otherNames;

member list challenged;

member list challengers;

member obj guildmaster;

member obj chosen;

member obj mover;

member string gmTitle;

member string charter;

member string website;

function int indexOf(list things, obj it) {
	obj thing;
	for (int i = 0x00; i < numInList(things); i++) {
		thing = things[i];
		if (thing == it) {
			return(i);
		}
	}
	return(0x00 - 0x01);
}

function void report(string news) {
	loc registry = 0x00, 0x00, (0x00 - 0x50);
	string name = getObjVar(this, "guildName");
	string abbreviation = getObjVar(this, "guildAbbreviation");
	int type = Q4RR();
	list args = this, name, abbreviation, type;
	multiMessageToLoc(registry, news, args);
	return();
}

function void request(string what, string wish) {
	loc registry = 0x00, 0x00, (0x00 - 0x50);
	list args = wish;
	multiMessageToLoc(registry, what, args);
	return();
}

function void tell(string kind, string news) {
	list all;
	copyList(all, members);
	list args = news;
	obj player;
	for (int i = 0x00; i < numInList(all); i++) {
		player = all[i];
		message(player, kind, args);
	}
	return();
}

function void findEnemies(list enemies) {
	obj stone;
	for (int i = 0x00; i < numInList(challenged); i++) {
		stone = challenged[i];
		if (isInList(challengers, stone)) {
			appendToList(enemies, stone);
		}
	}
	return();
}

function void inform(obj player, int belongs, string title, list enemies) {
	string name = getObjVar(this, "guildName");
	string abbreviation = getObjVar(this, "guildAbbreviation");
	int type = Q4RR();
	list args = belongs, name, abbreviation, type, title, guildmaster, gmTitle;
	appendToList(args, enemies);
	message(player, "updateGuildInfo", args);
	return();
}

function void update(obj player) {
	int i = indexOf(members, player);
	int belongs = 0x00;
	string title = " ";
	if (hasObjVar(player, "myGuildTitle")) {
		title = getObjVar(player, "myGuildTitle");
	}
	if (i >= 0x00) {
		belongs = 0x01;
		title = titles[i];
	}
	list enemies;
	findEnemies(enemies);
	inform(player, belongs, title, enemies);
	return();
}

function void updateAll() {
	list all;
	copyList(all, members);
	list allTitles;
	copyList(allTitles, titles);
	list enemies;
	findEnemies(enemies);
	obj player;
	string title;
	for (int i = 0x00; i < numInList(all); i++) {
		player = all[i];
		title = allTitles[i];
		if (isInList(members, player)) {
			inform(player, 0x01, title, enemies);
		}
	}
	return();
}

function void refresh() {
	if (!hasCallback(this, 0x05)) {
		callback(this, 0x05, 0x05);
	}
	return();
}

function int lordOf(int i, int master) {
	int lord = lords[i];
	if (lord >= 0x00) {
		return(lord);
	}
	if (master < 0x00) {
		return(i);
	}
	lord = lords[master];
	if (lord == i) {
		return(i);
	}
	return(master);
}

function void countVotes(int master, list ends, list votes) {
	int i;
	for (i = 0x00; i < numInList(members); i++) {
		appendToList(ends, 0x00 - 0x01);
		appendToList(votes, 0x00);
	}
	list path;
	int at;
	int end;
	int j;
	for (i = 0x00; i < numInList(members); i++) {
		clearList(path);
		at = i;
		end = ends[at];
		while ((end < 0x00) && !isInList(path, at)) {
			appendToList(path, at);
			at = lordOf(at, master);
			end = ends[at];
		}
		if (end < 0x00) {
			end = at;
		}
		for (j = 0x00; j < numInList(path); j++) {
			at = path[j];
			setItem(ends, end, at);
		}
		at = votes[end];
		setItem(votes, at + numInList(path), end);
	}
	return();
}

function int isLedBy(int lord, int master) {
	int at = lordOf(lord, master);
	while ((at != lord) && (at != master)) {
		at = lordOf(at, master);
	}
	return(at == master);
}

function void elect() {
	int master = indexOf(members, guildmaster);
	list ends;
	list votes;
	countVotes(master, ends, votes);
	int best = 0x00;
	if (master >= 0x00) {
		best = ends[master];
	}
	int most = votes[best];
	int count;
	for (int i = 0x00; i < numInList(members); i++) {
		count = votes[i];
		if (count > most) {
			most = count;
			best = i;
		}
	}
	if (isLedBy(best, master)) {
		return();
	}
	guildmaster = members[best];
	string name = names[best];
	takeMover();
	tell("guildMessage", name + " leads the guild now.");
	return();
}

function void join(obj player) {
	string name = Q4RE(player);
	appendToList(members, player);
	appendToList(names, name);
	appendToList(titles, " ");
	appendToList(lords, 0x00 - 0x01);
	setObjVar(player, "guildstoneId", this);
	copyObjVar(player, this, "guildName");
	copyObjVar(player, this, "guildAbbreviation");
	name = getObjVar(this, "guildName");
	systemMessage(player, "You are now a member of " + name + ".");
	update(player);
	return();
}

function void strike(obj player) {
	int i = indexOf(members, player);
	if (i < 0x00) {
		return();
	}
	removeItem(members, i);
	removeItem(names, i);
	removeItem(titles, i);
	removeItem(lords, i);
	int lord;
	for (int j = 0x00; j < numInList(lords); j++) {
		lord = lords[j];
		if (lord == i) {
			setItem(lords, 0x00 - 0x01, j);
		}
		if (lord > i) {
			setItem(lords, lord - 0x01, j);
		}
	}
	return();
}

function void settle() {
	if (numInList(members) == 0x00) {
		deleteObject(this);
		return();
	}
	refresh();
	return();
}

function void refuse(int i) {
	removeItem(candidates, i);
	removeItem(candidateNames, i);
	return();
}

function void forgetGone() {
	obj nobody = NULL();
	int count = numInList(members);
	while (indexOf(members, nobody) >= 0x00) {
		strike(nobody);
	}
	while (indexOf(candidates, nobody) >= 0x00) {
		refuse(indexOf(candidates, nobody));
	}
	while (isInList(accepted, nobody)) {
		removeSpecificItem(accepted, nobody);
	}
	while (isInList(challenged, nobody)) {
		removeSpecificItem(challenged, nobody);
	}
	while (isInList(challengers, nobody)) {
		removeSpecificItem(challengers, nobody);
	}
	if (numInList(members) < count) {
		settle();
	}
	return();
}

function void learn(obj stone, string name) {
	if (stone == this) {
		return();
	}
	int i = indexOf(others, stone);
	if (i < 0x00) {
		appendToList(others, stone);
		appendToList(otherNames, name);
		return();
	}
	string old = otherNames[i];
	if (old != name) {
		setItem(otherNames, name, i);
		tell("globalGuildMessage", "The guild " + old + " is now called " + name + ".");
	}
	return();
}

function string nameOf(obj stone) {
	string name = "";
	int i = indexOf(others, stone);
	if (i >= 0x00) {
		name = otherNames[i];
	}
	return(name);
}

function void tellOfWar(obj stone, string news) {
	if (isInList(challenged, stone) && isInList(challengers, stone)) {
		tell("guildMessage", "Your guild is now at war with " + nameOf(stone) + ".");
	} else {
		tell("guildMessage", news);
	}
	refresh();
	return();
}

function int may(obj user, int id) {
	if (!isInList(members, user)) {
		return(0x00);
	}
	if ((id == 0x02) || (id > 0x07)) {
		return(user == guildmaster);
	}
	return(0x01);
}

function void line(list layout, list texts, int x, string text) {
	int y = 0x28 + (numInList(texts) * 0x14);
	appendToList(layout, "{ text " + x + " " + y + " 0 " + numInList(texts) + " }");
	appendToList(texts, text);
	return();
}

function void option(list layout, list texts, int id, string text) {
	int y = 0x2B + (numInList(texts) * 0x14);
	appendToList(layout, "{ button 40 " + y + " 2117 2118 1 0 " + id + " }");
	line(layout, texts, 0x41, text);
	return();
}

function void show(obj user, int id, int okay, list layout, list texts) {
	int bottom = 0x32 + (numInList(texts) * 0x14);
	string frame = "{ resizepic 0 0 5170 620 " + (bottom + 0x46) + " }";
	list window = frame;
	concatList(window, layout);
	if (okay) {
		appendToList(window, "{ button 420 " + bottom + " 247 248 1 0 1 }");
	}
	appendToList(window, "{ button 490 " + bottom + " 241 242 1 0 0 }");
	openGenericGump(this, user, id, 0x0A, 0x14, window, texts);
	return();
}

function void choose(obj user, int id, string title, string nothing, list things, list rows, int page) {
	list layout;
	list texts;
	int first = page * 0x0F;
	if ((first < 0x00) || (first >= numInList(rows))) {
		first = 0x00;
	}
	line(layout, texts, 0x28, title);
	if (numInList(rows) == 0x00) {
		line(layout, texts, 0x28, nothing);
	}
	string row;
	obj thing;
	int y;
	int i;
	for (i = first; (i < numInList(rows)) && (i < (first + 0x0F)); i++) {
		if (numInList(things) > 0x00) {
			thing = things[i];
			y = 0x28 + (numInList(texts) * 0x14);
			appendToList(layout, "{ radio 40 " + y + " 208 209 0 " + objtoint(thing) + " }");
		}
		row = rows[i];
		line(layout, texts, 0x41, row);
	}
	if (i < numInList(rows)) {
		option(layout, texts, (first / 0x0F) + 0x03, "Next page");
	}
	if (first > 0x00) {
		option(layout, texts, (first / 0x0F) + 0x01, "Previous page");
	}
	show(user, id, 0x01, layout, texts);
	return();
}

function int picked(obj user, int id, list things, int closeId, list selectList) {
	if (!may(user, id)) {
		return(0x00 - 0x01);
	}
	if (closeId > 0x01) {
		open(user, id, closeId - 0x02);
		return(0x00 - 0x01);
	}
	if ((closeId == 0x00) || (numInList(selectList) == 0x00)) {
		return(0x00 - 0x01);
	}
	int pick = selectList[0x00];
	obj thing;
	for (int i = 0x00; i < numInList(things); i++) {
		thing = things[i];
		if (objtoint(thing) == pick) {
			return(i);
		}
	}
	return(0x00 - 0x01);
}

function void look(obj user, int id, int closeId) {
	if (closeId == 0x01) {
		open(user, 0x01, 0x00);
	}
	if (closeId > 0x01) {
		open(user, id, closeId - 0x02);
	}
	return();
}

function void ask(obj user, int id, string question, int most) {
	stringQuery(user, this, id, question + " (" + most + " characters max):", 0x01, 0x01, most, "");
	return();
}

function int takes(obj sender, int button, string text, int most, string what) {
	if (!may(sender, 0x02) || (button != 0x01) || (text == "")) {
		return(0x00);
	}
	if (strlen(text) > most) {
		systemMessage(sender, "That " + what + " is too long.");
		return(0x00);
	}
	if ((plainName(text) == "") || isObscene(text)) {
		systemMessage(sender, "That " + what + " is disallowed.");
		return(0x00);
	}
	return(0x01);
}

function void rosterRows(list rows) {
	string row;
	string title;
	obj player;
	for (int i = 0x00; i < numInList(members); i++) {
		row = names[i];
		title = titles[i];
		player = members[i];
		if (player == guildmaster) {
			title = gmTitle;
		}
		if (title != " ") {
			row = row + ", " + title;
		}
		appendToList(rows, row);
	}
	return();
}

function void warRows(list rows) {
	string row;
	obj stone;
	int i;
	for (i = 0x00; i < numInList(challenged); i++) {
		stone = challenged[i];
		row = "We have declared war on ";
		if (isInList(challengers, stone)) {
			row = "We are at war with ";
		}
		appendToList(rows, row + nameOf(stone));
	}
	for (i = 0x00; i < numInList(challengers); i++) {
		stone = challengers[i];
		if (!isInList(challenged, stone)) {
			appendToList(rows, nameOf(stone) + " has declared war on us");
		}
	}
	return();
}

function void enemyRows(list rows) {
	obj stone;
	for (int i = 0x00; i < numInList(challenged); i++) {
		stone = challenged[i];
		appendToList(rows, nameOf(stone));
	}
	return();
}

function void mainMenu(obj user) {
	list layout;
	list texts;
	int i = lordOf(indexOf(members, user), indexOf(members, guildmaster));
	string name = getObjVar(this, "guildName");
	string lord = names[i];
	line(layout, texts, 0x28, name);
	option(layout, texts, 0x14, "Recruit someone into the guild.");
	option(layout, texts, 0x03, "View the current roster.");
	option(layout, texts, 0x04, "View the guild's charter.");
	option(layout, texts, 0x05, "Declare your fealty. You are currently loyal to: " + lord);
	if (Q4RU(Q4RR()) != "") {
		line(layout, texts, 0x41, "Guild abbreviation always displayed to unguilded people.");
	} else {
		if (hasObjVar(user, "displayGuildAbbr")) {
			option(layout, texts, 0x15, "Turn off showing your guild's abbreviation in your name to unguilded people.");
		} else {
			option(layout, texts, 0x15, "Turn on showing your guild's abbreviation in your name to unguilded people.");
		}
	}
	option(layout, texts, 0x16, "Resign from the guild.");
	option(layout, texts, 0x06, "View list of candidates who have been sponsored to the guild.");
	option(layout, texts, 0x07, "View list of guilds you are at war with.");
	if (user == guildmaster) {
		option(layout, texts, 0x02, "Access guildmaster functions.");
	}
	show(user, 0x01, 0x00, layout, texts);
	return();
}

function string soon(int id, string text) {
	if (hasCallback(this, id)) {
		return(text + " CURRENTLY NOT AVAILABLE.");
	}
	return(text);
}

function void masterMenu(obj user) {
	list layout;
	list texts;
	string kind = "Standard";
	if (Q4RR() == 0x02) {
		kind = "Order";
	}
	if (Q4RR() == 0x03) {
		kind = "Chaos";
	}
	line(layout, texts, 0x28, "GUILDMASTER FUNCTIONS");
	option(layout, texts, 0x17, soon(0x01, "Set the guild name."));
	option(layout, texts, 0x18, soon(0x02, "Set the guild's abbreviation."));
	if (hasCallback(this, 0x06)) {
		option(layout, texts, 0x0E, soon(0x06, "Change the type of guild."));
	} else {
		option(layout, texts, 0x0E, "Change the type of guild. Current guild type: " + kind);
	}
	option(layout, texts, 0x19, "Set the guild's charter.");
	option(layout, texts, 0x08, "Dismiss a member.");
	option(layout, texts, 0x09, "Declare war.");
	option(layout, texts, 0x0A, "Declare peace.");
	option(layout, texts, 0x0B, "Accept a candidate seeking membership.");
	option(layout, texts, 0x0C, "Refuse a candidate seeking membership.");
	option(layout, texts, 0x1A, "Set the guildmaster's title.");
	option(layout, texts, 0x0D, "Grant a title to another member.");
	option(layout, texts, 0x1B, soon(0x03, "Move this guildstone."));
	option(layout, texts, 0x01, "Return to the main menu.");
	show(user, 0x02, 0x00, layout, texts);
	return();
}

function void charterWindow(obj user) {
	list layout;
	list texts;
	string text = charter;
	if (text == "") {
		text = "No charter has been defined.";
	}
	line(layout, texts, 0x28, "GUILD CHARTER");
	line(layout, texts, 0x28, text);
	option(layout, texts, 0x02, "Visit the guild website:");
	line(layout, texts, 0x41, "http://" + website);
	show(user, 0x04, 0x01, layout, texts);
	return();
}

function void typeMenu(obj user) {
	list layout;
	list texts;
	string order = "Order guild";
	string chaos = "Chaos guild";
	if (!Q56L(user, 0x02)) {
		order = order + " (Ineligible)";
	}
	if (!Q56L(user, 0x03)) {
		chaos = chaos + " (Ineligible)";
	}
	line(layout, texts, 0x28, "Please select the type of guild you would like to change to");
	option(layout, texts, 0x01, "Standard guild");
	option(layout, texts, 0x02, order);
	option(layout, texts, 0x03, chaos);
	show(user, 0x0E, 0x00, layout, texts);
	return();
}

function void open(obj user, int id, int page) {
	list things;
	list rows;
	if (!may(user, id)) {
		return();
	}
	switch(id) {
	case 0x01
		mainMenu(user);
		break;
	case 0x02
		masterMenu(user);
		break;
	case 0x03
		rosterRows(rows);
		choose(user, id, "Roster", "", things, rows, page);
		break;
	case 0x04
		charterWindow(user);
		break;
	case 0x05
		choose(user, id, "Declare your fealty", "", members, names, page);
		break;
	case 0x06
		choose(user, id, "Candidates", "There are currently no candidates for membership.", things, candidateNames, page);
		break;
	case 0x07
		warRows(rows);
		choose(user, id, "WARFARE STATUS", "There are no current wars.", things, rows, page);
		break;
	case 0x08
		choose(user, id, "Whom do you wish to dismiss?", "", members, names, page);
		break;
	case 0x09
		choose(user, id, "Select the guild you wish to declare war on.", "There are no other guilds.", others, otherNames, page);
		break;
	case 0x0A
		enemyRows(rows);
		choose(user, id, "Select the guild you wish to declare peace with.", "There are no current wars.", challenged, rows, page);
		break;
	case 0x0B
		choose(user, id, "Accept a candidate seeking membership.", "There are currently no candidates for membership.", candidates, candidateNames, page);
		break;
	case 0x0C
		choose(user, id, "Refuse a candidate seeking membership.", "There are currently no candidates for membership.", candidates, candidateNames, page);
		break;
	case 0x0D
		rosterRows(rows);
		choose(user, id, "Grant a title to a guild member.", "", members, rows, page);
		break;
	case 0x0E
		typeMenu(user);
		break;
	}
	return();
}

function void leaveHouse() {
	if (hasObjVar(this, "myHome")) {
		obj home = getObjVar(this, "myHome");
		if (isValid(home)) {
			Q58T(home);
		}
	}
	return();
}

function void takeMover() {
	obj old = mover;
	mover = NULL();
	if (isValid(old)) {
		deleteObject(old);
	}
	return();
}

function void giveMover(obj user) {
	takeMover();
	mover = createNoResObjectIn(0x1869, getBackpack(user));
	if (mover == NULL()) {
		return();
	}
	setObjVar(mover, "lookAtText", "a guildstone teleporter");
	setObjVar(mover, "guildstone", this);
	attachScript(mover, "guildmover");
	systemMessage(user, "Use the teleporting object placed in your backpack to move this guildstone.");
	return();
}

function string objection(obj player) {
	if (!isPlayer(player)) {
		return("You may only recruit players into the guild.");
	}
	if (isDead(player)) {
		return("Only the living may be recruited.");
	}
	if (isInList(members, player)) {
		return("They are already a guildmember!");
	}
	if (isInList(accepted, player)) {
		return("They have already been accepted for membership, and merely need to use the Guildstone to gain full membership.");
	}
	if (isInList(candidates, player)) {
		return("They are already a candidate.");
	}
	if (hasObjVar(player, "guildstoneId")) {
		return("You can only recruit candidates who are not already in a guild.");
	}
	if (!Q56L(player, Q4RR())) {
		return("That person does not meet the requirements of this guild.");
	}
	if (numInList(candidates) > 0x0B) {
		return("There are already a dozen candidates awaiting a decision. You cannot submit a candidate at this time.");
	}
	return("");
}

trigger creation {
	setObjVar(this, "guildAbbreviation", "none");
	gmTitle = "Guildmaster";
	website = "www.ultimaonline.com";
	report("newGuild");
	report("sendOtherGuilds");
	return(0x01);
}

trigger objectloaded {
	report("IAmHere");
	report("sendOtherGuilds");
	forgetGone();
	return(0x01);
}

trigger destroyed {
	report("deadGuild");
	tell("guildGone", "");
	leaveHouse();
	takeMover();
	return(0x01);
}

trigger decay {
	return(0x00);
}

trigger use {
	if (isInList(members, user)) {
		if (isValid(mover) && (user != guildmaster)) {
			systemMessage(user, "Your guildmaster is in the process of moving your stone");
		}
		open(user, 0x01, 0x00);
		return(0x00);
	}
	if ((numInList(members) > 0x00) && !isInList(accepted, user)) {
		systemMessage(user, "You are not a member of this guild! To join, ask a current member to invite you into the guild.");
		return(0x00);
	}
	if (hasObjVar(user, "guildstoneId")) {
		systemMessage(user, "If you wish to join this guild, you must first resign from your current one.");
		return(0x00);
	}
	if (!Q56L(user, Q4RR())) {
		systemMessage(user, "You do not meet the requirements of this guild.");
		return(0x00);
	}
	if (numInList(members) == 0x00) {
		guildmaster = user;
		systemMessage(user, "You are the first member of this guild.");
	}
	removeSpecificItem(accepted, user);
	join(user);
	open(user, 0x01, 0x00);
	return(0x00);
}

trigger callback(0x05) {
	if (numInList(members) > 0x00) {
		elect();
		updateAll();
	}
	return(0x01);
}

trigger genericgump(0x01) {
	if (!may(user, 0x01)) {
		return(0x00);
	}
	switch(closeId) {
	case 0x14
		systemMessage(user, "Target the player whom you wish to recruit into the guild.");
		targetObj(user, this);
		break;
	case 0x15
		if (Q4RU(Q4RR()) != "") {
			systemMessage(user, "Members of virtue guilds must always display their affiliation.");
		} else {
			if (hasObjVar(user, "displayGuildAbbr")) {
				removeObjVar(user, "displayGuildAbbr");
			} else {
				setObjVar(user, "displayGuildAbbr", 0x01);
			}
		}
		open(user, 0x01, 0x00);
		break;
	case 0x16
		list none;
		message(user, "removedFromGuild", none);
		strike(user);
		settle();
		break;
	default
		open(user, closeId, 0x00);
		break;
	}
	return(0x00);
}

trigger genericgump(0x02) {
	if (!may(user, 0x02)) {
		return(0x00);
	}
	switch(closeId) {
	case 0x17
		if (hasCallback(this, 0x01)) {
			systemMessage(user, "You cannot change the name of this guild that frequently!");
		} else {
			ask(user, 0x01, "Enter new guild name", 0x28);
		}
		break;
	case 0x18
		if (hasCallback(this, 0x02)) {
			systemMessage(user, "You cannot change the abbreviation for this guild that frequently!");
		} else {
			ask(user, 0x02, "Enter new guild abbreviation", 0x04);
		}
		break;
	case 0x19
		ask(user, 0x03, "Enter the new guild charter", 0x32);
		break;
	case 0x1A
		ask(user, 0x05, "Enter new guildmaster title", 0x14);
		break;
	case 0x1B
		if (hasCallback(this, 0x03)) {
			systemMessage(user, "You can only teleport a guildstone once a week.");
		} else {
			giveMover(user);
		}
		break;
	default
		open(user, closeId, 0x00);
		break;
	}
	return(0x00);
}

trigger genericgump(0x03) {
	look(user, 0x03, closeId);
	return(0x00);
}

trigger genericgump(0x04) {
	if (closeId == 0x02) {
		webBrowse(user, "http://" + website);
	}
	if (closeId == 0x01) {
		open(user, 0x01, 0x00);
	}
	return(0x00);
}

trigger genericgump(0x05) {
	int i = picked(user, 0x05, members, closeId, selectList);
	if (i < 0x00) {
		return(0x00);
	}
	setItem(lords, i, indexOf(members, user));
	obj lord = members[i];
	if (lord == user) {
		systemMessage(user, "You are now loyal only to yourself.");
	}
	refresh();
	open(user, 0x01, 0x00);
	return(0x00);
}

trigger genericgump(0x06) {
	look(user, 0x06, closeId);
	return(0x00);
}

trigger genericgump(0x07) {
	look(user, 0x07, closeId);
	return(0x00);
}

trigger genericgump(0x08) {
	int i = picked(user, 0x08, members, closeId, selectList);
	if (i < 0x00) {
		return(0x00);
	}
	obj player = members[i];
	strike(player);
	update(player);
	settle();
	open(user, 0x02, 0x00);
	return(0x00);
}

trigger genericgump(0x09) {
	int i = picked(user, 0x09, others, closeId, selectList);
	if (i < 0x00) {
		return(0x00);
	}
	obj stone = others[i];
	if (isInList(challenged, stone)) {
		systemMessage(user, "You have already declared war against that guild.");
		return(0x00);
	}
	if (hasCallback(this, 0x04)) {
		systemMessage(user, "Your guild has declared peace within the last hour.");
		return(0x00);
	}
	appendToList(challenged, stone);
	list args;
	multimessage(stone, "warDeclared", args);
	tellOfWar(stone, "Your guild has declared war on " + nameOf(stone) + ".");
	open(user, 0x02, 0x00);
	return(0x00);
}

trigger genericgump(0x0A) {
	int i = picked(user, 0x0A, challenged, closeId, selectList);
	if (i < 0x00) {
		return(0x00);
	}
	obj stone = challenged[i];
	removeItem(challenged, i);
	list args;
	multimessage(stone, "peaceDeclared", args);
	tell("guildMessage", "Your guild has declared peace with " + nameOf(stone) + ".");
	callback(this, 0x0E10, 0x04);
	refresh();
	open(user, 0x02, 0x00);
	return(0x00);
}

trigger genericgump(0x0B) {
	int i = picked(user, 0x0B, candidates, closeId, selectList);
	if (i < 0x00) {
		return(0x00);
	}
	obj player = candidates[i];
	refuse(i);
	appendToList(accepted, player);
	string name = getObjVar(this, "guildName");
	systemMessage(player, "You have been accepted into " + name + ". Use its guildstone to become a member.");
	open(user, 0x02, 0x00);
	return(0x00);
}

trigger genericgump(0x0C) {
	int i = picked(user, 0x0C, candidates, closeId, selectList);
	if (i < 0x00) {
		return(0x00);
	}
	refuse(i);
	open(user, 0x02, 0x00);
	return(0x00);
}

trigger genericgump(0x0D) {
	int i = picked(user, 0x0D, members, closeId, selectList);
	if (i < 0x00) {
		return(0x00);
	}
	chosen = members[i];
	ask(user, 0x06, "Enter the new title for this guild member or 'none' to remove a title", 0x14);
	return(0x00);
}

trigger genericgump(0x0E) {
	if (!may(user, 0x0E) || (closeId < 0x01) || (closeId > 0x03)) {
		return(0x00);
	}
	if (hasCallback(this, 0x06)) {
		systemMessage(user, "You have already changed your guild type recently.");
		return(0x00);
	}
	int type = closeId;
	if (type == 0x01) {
		type = 0x00;
	}
	if (type == Q4RR()) {
		systemMessage(user, "Your guild is already of that type.");
		return(0x00);
	}
	if (!Q56L(user, type)) {
		systemMessage(user, "You don't meet the requirements to change to that type of guild.");
		return(0x00);
	}
	setObjVar(this, "guildType", type);
	report("IAmHere");
	callback(this, 0x00093A80, 0x06);
	refresh();
	open(user, 0x02, 0x00);
	return(0x00);
}

trigger textentry(0x01) {
	if (!hasCallback(this, 0x01) && takes(sender, button, text, 0x28, "name")) {
		request("requestChangeName", text);
		open(sender, 0x02, 0x00);
	}
	return(0x00);
}

trigger textentry(0x02) {
	if (!hasCallback(this, 0x02) && takes(sender, button, text, 0x04, "abbreviation")) {
		request("requestChangeAbbr", text);
		open(sender, 0x02, 0x00);
	}
	return(0x00);
}

trigger textentry(0x03) {
	if (takes(sender, button, text, 0x32, "charter")) {
		charter = text;
	}
	if (may(sender, 0x02)) {
		ask(sender, 0x04, "Enter the new website for the guild", 0x32);
	}
	return(0x00);
}

trigger textentry(0x04) {
	if (takes(sender, button, text, 0x32, "website")) {
		website = text;
	}
	open(sender, 0x02, 0x00);
	return(0x00);
}

trigger textentry(0x05) {
	if (takes(sender, button, text, 0x14, "title")) {
		gmTitle = text;
		refresh();
	}
	open(sender, 0x02, 0x00);
	return(0x00);
}

trigger textentry(0x06) {
	string title = text;
	if (title == "none") {
		title = " ";
	}
	int i = indexOf(members, chosen);
	if ((i >= 0x00) && takes(sender, button, text, 0x14, "title")) {
		setItem(titles, title, i);
		update(chosen);
	}
	open(sender, 0x02, 0x00);
	return(0x00);
}

trigger targetobj {
	if ((usedon == NULL()) || !may(user, 0x01)) {
		return(0x00);
	}
	string text = objection(usedon);
	if (text != "") {
		systemMessage(user, text);
		return(0x00);
	}
	string name = Q4RE(usedon);
	appendToList(candidates, usedon);
	appendToList(candidateNames, name);
	list args = name + " has been sponsored for membership.";
	message(guildmaster, "guildMessage", args);
	name = getObjVar(this, "guildName");
	systemMessage(usedon, "You have been sponsored for membership in " + name + ".");
	return(0x00);
}

trigger message("canChangeName") {
	string name = args[0x00];
	setObjVar(this, "guildName", name);
	setObjVar(this, "lookAtText", "The Guildstone for " + name);
	callback(this, 0x00093A80, 0x01);
	refresh();
	return(0x01);
}

trigger message("cannotChangeName") {
	systemMessage(guildmaster, "There is already a guild with that name on this shard.");
	return(0x01);
}

trigger message("canChangeAbbr") {
	string abbreviation = args[0x00];
	setObjVar(this, "guildAbbreviation", abbreviation);
	callback(this, 0x00093A80, 0x02);
	refresh();
	return(0x01);
}

trigger message("cannotChangeAbbr") {
	systemMessage(guildmaster, "There is already a guild with that abbreviation on this shard.");
	return(0x01);
}

trigger message("otherGuildsUpdate") {
	list all;
	copyList(all, args[0x00]);
	clearList(others);
	clearList(otherNames);
	obj stone;
	string name;
	for (int i = 0x00; i < numInList(all); i++) {
		stone = oprlist(all[i], 0x00);
		if (stone != this) {
			name = oprlist(all[i], 0x01);
			appendToList(others, stone);
			appendToList(otherNames, name);
		}
	}
	return(0x01);
}

trigger message("updatedGuildList") {
	obj stone = args[0x00];
	string name = args[0x01];
	learn(stone, name);
	return(0x01);
}

trigger message("disbanded") {
	obj stone = args[0x00];
	int i = indexOf(others, stone);
	if (i < 0x00) {
		return(0x01);
	}
	tell("globalGuildMessage", "The guild " + nameOf(stone) + " has been disbanded.");
	removeItem(others, i);
	removeItem(otherNames, i);
	removeSpecificItem(challenged, stone);
	removeSpecificItem(challengers, stone);
	refresh();
	return(0x01);
}

trigger message("warDeclared") {
	if (!isInList(challengers, sender)) {
		appendToList(challengers, sender);
	}
	tellOfWar(sender, nameOf(sender) + " has declared war on your guild.");
	return(0x01);
}

trigger message("peaceDeclared") {
	removeSpecificItem(challengers, sender);
	tell("guildMessage", nameOf(sender) + " has declared peace with your guild.");
	refresh();
	return(0x01);
}

trigger message("updateMyGuildInfo") {
	report("IAmHere");
	update(sender);
	return(0x01);
}

trigger message("removeFromGuild") {
	strike(sender);
	settle();
	return(0x01);
}

trigger message("moveHere") {
	obj user = args[0x00];
	obj house = args[0x01];
	if (sender != mover) {
		systemMessage(user, "This teleporting object cannot determine what guildstone to teleport");
		return(0x00);
	}
	if (user != guildmaster) {
		systemMessage(user, "You are not the guildmaster.");
		return(0x00);
	}
	leaveHouse();
	Q58I(house, this);
	setObjVar(this, "myHome", house);
	teleport(this, getLocation(user));
	callback(this, 0x00093A80, 0x03);
	takeMover();
	return(0x00);
}

trigger message("moverGone") {
	if (sender == mover) {
		mover = NULL();
	}
	return(0x01);
}
