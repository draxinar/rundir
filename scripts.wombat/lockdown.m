inherits housestuff;

trigger wasgotten {
	systemMessage(getter, "That is locked down.");
	return(0x00);
}

trigger decay {
	return(multiAround(getLocation(this)) == NULL());
}
