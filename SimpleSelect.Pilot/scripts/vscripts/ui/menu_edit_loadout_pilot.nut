
function main()
{
	Globalize( InitEditPilotLoadoutMenu )
	Globalize( OnOpenEditPilotLoadoutMenu )
	Globalize( OnCloseEditPilotLoadoutMenu )
	Globalize( OnNavigateBackEditPilotLoadoutMenu )
	Globalize( GetPilotLoadoutRenameText )
	Globalize( SetPilotLoadoutName )
	Globalize( SelectPilotLoadoutRenameText )
	Globalize( ToggleCurrentLoadoutGender )
    Globalize( PW_Choose )
    Globalize( PW_Preview )
    Globalize( PW_Restore )
    Globalize( PW_StyleForSlot )
    Globalize( PW_RequestStyles )
    Globalize( PW_ReceiveStyles )
}

function InitEditPilotLoadoutMenu()
{
	file.menu <- GetMenu( "EditPilotLoadoutMenu" )
	local menu = file.menu

	uiGlobal.navigateBackCallbacks[ menu ] <- Bind( OnNavigateBackEditPilotLoadoutMenu )

	local buttons = GetElementsByClassname( menu, "PilotPrimaryClass" )
	buttons.extend( GetElementsByClassname( menu, "PilotSecondaryClass" ) )
	buttons.extend( GetElementsByClassname( menu, "PilotSidearmClass" ) )
	buttons.extend( GetElementsByClassname( menu, "PilotAbilityClass" ) )
	buttons.extend( GetElementsByClassname( menu, "PilotOrdnanceClass" ) )
	buttons.extend( GetElementsByClassname( menu, "PilotPassiveClass" ) )
	foreach ( button in buttons )
	{
		button.SetParentMenu( menu )
		button.AddEventHandler( UIE_CLICK, OnEditPilotSlotButton_Activate )
	}

	uiGlobal.sspSerial <- 0
    uiGlobal.sspChosen <- {}
    uiGlobal.sspFocus <- null
    uiGlobal.sspPreview <- false
    if ( !( "pwStyles" in uiGlobal ) )
        uiGlobal.pwStyles <- {}
    AddEventHandlerToButtonClass( menu, "PilotStyleClass", UIE_CLICK, PW_Choose )
    AddEventHandlerToButtonClass( menu, "PilotStyleClass", UIE_GET_FOCUS, PW_Preview )
    AddEventHandlerToButtonClass( menu, "PilotStyleClass", UIE_LOSE_FOCUS, PW_Restore )
    file.menuTitle <- menu.GetChild( "MenuTitle" )
	file.renameEditBox <- menu.GetChild( "RenameEditBox" )
	file.cancellingRename <- false
	file.menuClosing <- false

	AddEventHandlerToButton( menu, "RenameEditBox", UIE_LOSE_FOCUS, Bind( OnRenameEditBox_LostFocus ) )
}

function OnOpenEditPilotLoadoutMenu()
{
	local menu = file.menu

	AddMenuElementsByClassname( menu, PILOT_BODY_IMAGE )
	AddMenuElementsByClassname( menu, PILOT_PRIMARY_IMAGE )
	AddMenuElementsByClassname( menu, PILOT_SECONDARY_IMAGE )
	AddMenuElementsByClassname( menu, PILOT_SIDEARM_IMAGE )

	AddMenuElementsByClassname( menu, PILOT_PRIMARY_NAME )
	AddMenuElementsByClassname( menu, PILOT_PRIMARY_ATTACHMENT_NAME )
	AddMenuElementsByClassname( menu, PILOT_PRIMARY_MOD_NAME )
	AddMenuElementsByClassname( menu, PILOT_SECONDARY_NAME )
	AddMenuElementsByClassname( menu, PILOT_SIDEARM_NAME )
	AddMenuElementsByClassname( menu, PILOT_SPECIAL_NAME )
	AddMenuElementsByClassname( menu, PILOT_ORDNANCE_NAME )
	AddMenuElementsByClassname( menu, PILOT_PASSIVE1_NAME )
	AddMenuElementsByClassname( menu, PILOT_PASSIVE2_NAME )
	AddMenuElementsByClassname( menu, PILOT_RACE_NAME )

	AddMenuElementsByClassname( menu, PILOT_PRIMARY_ATTACHMENT_ICON )
	AddMenuElementsByClassname( menu, PILOT_PRIMARY_MOD_ICON )
	AddMenuElementsByClassname( menu, PILOT_SPECIAL_ICON )
	AddMenuElementsByClassname( menu, PILOT_ORDNANCE_ICON )
	AddMenuElementsByClassname( menu, PILOT_PASSIVE1_ICON )
	AddMenuElementsByClassname( menu, PILOT_PASSIVE2_ICON )

	AddMenuElementsByClassname( menu, PILOT_PRIMARY_DESC )
	AddMenuElementsByClassname( menu, PILOT_SECONDARY_DESC )
	AddMenuElementsByClassname( menu, PILOT_SIDEARM_DESC )
	AddMenuElementsByClassname( menu, PILOT_SPECIAL_DESC )
	AddMenuElementsByClassname( menu, PILOT_ORDNANCE_DESC )
	AddMenuElementsByClassname( menu, PILOT_PASSIVE1_DESC )
	AddMenuElementsByClassname( menu, PILOT_PASSIVE2_DESC )

	local loadout = UI_GetCustomPilotLoadout( menu.loadoutIDBeingEdited )
	local loadoutName = GetLoadoutName( loadout )

	file.menuTitle.SetUTF8Text( loadoutName )
	file.renameEditBox.SetUTF8Text( loadoutName )
	file.menuClosing = false
    uiGlobal.sspPreview = false
    PW_RequestStyles()

	UpdatePilotLoadoutElems( menu, loadout )
	UpdateEditPilotLoadoutNewStatus()
}

function OnCloseEditPilotLoadoutMenu()
{
	file.menuClosing = true
}

function OnNavigateBackEditPilotLoadoutMenu()
{
	local menu = file.menu

	if ( !Durango_IsDurango() && GetFocus() == file.renameEditBox )
	{
		file.cancellingRename = true
		FocusDefault( menu )

		return
}

	if ( uiGlobal.activeMenu == menu )
		CloseTopMenu()
}

function UpdateEditPilotLoadoutNewStatus()
{
	local menu = file.menu
	local buttons

	buttons = GetElementsByClassname( menu, "PilotPrimaryClass" )
	foreach( button in buttons )
	{
		button.SetNew( HasAnyNewItem( itemType.PILOT_PRIMARY ) )
	}

	buttons = GetElementsByClassname( menu, "PilotSecondaryClass" )
	foreach( button in buttons )
	{
		button.SetNew( HasAnyNewItem( itemType.PILOT_SECONDARY ) )
	}

	buttons = GetElementsByClassname( menu, "PilotSidearmClass" )
	foreach( button in buttons )
	{
		button.SetNew( HasAnyNewItem( itemType.PILOT_SIDEARM ) )
	}

	buttons = GetElementsByClassname( menu, "PilotAbilityClass" )
	foreach( button in buttons )
	{
		button.SetNew( HasAnyNewItem( itemType.PILOT_SPECIAL ) )
	}

	buttons = GetElementsByClassname( menu, "PilotOrdnanceClass" )
	foreach( button in buttons )
	{
		button.SetNew( HasAnyNewItem( itemType.PILOT_ORDNANCE ) )
	}

	buttons = GetElementsByClassname( menu, "PilotPassiveClass" )
	foreach( button in buttons )
	{
		local buttonID = button.GetScriptID().tointeger()

		if ( buttonID == 5 )
			button.SetNew( HasAnyNewItem( itemType.PILOT_PASSIVE1 ) )
		else if ( buttonID == 6 )
			button.SetNew( HasAnyNewItem( itemType.PILOT_PASSIVE2 ) )
	}
}


function OnEditPilotSlotButton_Activate( button )
{
	local buttonID = button.GetScriptID().tointeger()
	uiGlobal.loadoutTypeBeingEdited = "pilot"

	switch ( buttonID )
	{
		case 0:
			uiGlobal.itemTypeBeingEdited = itemType.PILOT_PRIMARY
			OpenSubmenu( GetMenu( "WeaponSelectMenu" ) )
			break

		case 1:
			uiGlobal.itemTypeBeingEdited = itemType.PILOT_SECONDARY
			OpenSubmenu( GetMenu( "WeaponSelectMenu" ) )
			break

		case 2:
			uiGlobal.itemTypeBeingEdited = itemType.PILOT_SIDEARM
			OpenSubmenu( GetMenu( "WeaponSelectMenu" ) )
			break

		case 3:
			uiGlobal.itemTypeBeingEdited = itemType.PILOT_SPECIAL
			OpenSubmenu( GetMenu( "AbilitySelectMenu" ) )
			break

		case 4:
			uiGlobal.itemTypeBeingEdited = itemType.PILOT_ORDNANCE
			OpenSubmenu( GetMenu( "AbilitySelectMenu" ) )
			break

		case 5:
			uiGlobal.itemTypeBeingEdited = itemType.PILOT_PASSIVE1
			OpenSubmenu( GetMenu( "PassiveSelectMenu" ) )
			break

		case 6:
			uiGlobal.itemTypeBeingEdited = itemType.PILOT_PASSIVE2
			OpenSubmenu( GetMenu( "PassiveSelectMenu" ) )
			break

		case 7:
			ToggleCurrentLoadoutGender()
			break

		default:
			break
	}
}


function ToggleCurrentLoadoutGender()
{
	Assert( uiGlobal.loadoutTypeBeingEdited == "pilot" )

	local menu = file.menu
	local loadoutIndex = menu.loadoutIDBeingEdited
	local loadout = UI_GetCustomPilotLoadout( loadoutIndex )
	local count = PersistenceGetEnumCount( "pilotRace" )
	local race = loadout.race

	if ( race == null )
		race = PersistenceGetEnumItemNameForIndex( "pilotRace", 0 )

	local index = PersistenceGetEnumIndexForItemName( "pilotRace", race )

	// cycle through the options
	index++
	index %= count
	race = PersistenceGetEnumItemNameForIndex( "pilotRace", index )

	UI_SetLoadoutProperty( uiGlobal.loadoutTypeBeingEdited, loadoutIndex, "race", race )
	UpdatePilotLoadoutElems( menu, loadout, null)
}


function OnRenameEditBox_LostFocus( elem )
{
	if ( file.menuClosing )
		return

	local menu = file.menu
	local oldName = GetLoadoutName( UI_GetCustomPilotLoadout( menu.loadoutIDBeingEdited ) )
	local newName = GetPilotLoadoutRenameText()

	// If all whitespace entered reset to previous name
	newName = strip( newName )
	if ( newName == "" || file.cancellingRename )
		newName = oldName

	file.cancellingRename = false

	SetPilotLoadoutName( newName )

	if ( newName != oldName )
		EmitUISound( "Menu.Accept" )
}


function GetPilotLoadoutRenameText()
{
	return file.renameEditBox.GetTextEntryUTF8Text()
}


function SetPilotLoadoutName( name )
{
	local menu = file.menu

	if ( LoadoutNameIsToken( name ) )
		name = TranslateTokenToUTF8( name )

	name = strip(name)
	if (name == "")
		return

	file.menuTitle.SetUTF8Text( name )
	file.renameEditBox.SetUTF8Text( name )

	if ( IsConnected() )
	{
		UI_SetLoadoutProperty( "pilot", menu.loadoutIDBeingEdited, "name", name )
	}
}


function SelectPilotLoadoutRenameText()
{
	file.renameEditBox.SelectAll()
}

function PW_Choose( button )
{
    local menu = GetMenu( "EditPilotLoadoutMenu" )
    local title = menu.GetChild( "MenuTitle" )
    try
    {
        if ( !IsConnected() )
        {
            title.SetUTF8Text( "Connect to a lobby to save" )
            return
        }
        local loadout = UI_GetCustomPilotLoadout( menu.loadoutIDBeingEdited )
        local styles = [ "cq", "br", "dm" ]
        local choice = button.GetScriptID().tointeger() - 9
        local style = styles[choice]
        local slot = menu.loadoutIDBeingEdited.tointeger()
        if ( slot < 0 || slot >= PersistenceGetArrayCount( "pilotLoadouts" ) )
            return
        uiGlobal.sspSerial = (uiGlobal.sspSerial % 30000) + 1
        uiGlobal.pwStyles[slot] <- style
        uiGlobal.sspChosen[slot] <- style
        ClientCommand( "SetLoadoutProperty pilot " + slot + " sspStyle " + style )
        UpdatePilotLoadoutElems( menu, loadout )
    }
    catch ( err )
    {
        title.SetUTF8Text( "Save - " + err )
    }
}

function PW_Preview( button )
{
    local menu = GetMenu( "EditPilotLoadoutMenu" )
    local title = menu.GetChild( "MenuTitle" )
    try
    {
        local loadout = UI_GetCustomPilotLoadout( menu.loadoutIDBeingEdited )
        local preview = clone loadout
        local choice = button.GetScriptID().tointeger() - 9
        local codes = [ "cq", "br", "dm" ]
        uiGlobal.sspPreview = true
        preview.pwStyle <- codes[choice]
        // The title always displays the actual custom name.
        UpdatePilotLoadoutElems( menu, preview )
    }
    catch ( err )
    {
        title.SetUTF8Text( "Preview - " + err )
    }
}

function PW_Restore( button )
{
    uiGlobal.sspPreview = false
    local menu = GetMenu( "EditPilotLoadoutMenu" )
    if ( uiGlobal.activeMenu != menu )
        return
    local loadout = UI_GetCustomPilotLoadout( menu.loadoutIDBeingEdited )
    menu.GetChild( "MenuTitle" ).SetUTF8Text( GetLoadoutName( loadout ) )
    UpdatePilotLoadoutElems( menu, loadout )
}


function PW_StyleForSlot( slot, loadout )
{
    if ( slot in uiGlobal.pwStyles )
        return uiGlobal.pwStyles[slot]
    return "br"
}

function PW_RequestStyles()
{
    if ( !IsConnected() )
        return
    uiGlobal.sspSerial = (uiGlobal.sspSerial % 30000) + 1
    ClientCommand( "SetLoadoutProperty pilot 0 sspRead " + uiGlobal.sspSerial )
}

function PW_ReceiveStyles( serial, first, second, third )
{
    // Discard replies superseded by a newer menu open or explicit click.
    if ( serial != uiGlobal.sspSerial )
        return
    local decoded = {}
    local codes = [ "br", "cq", "dm" ]
    local slot = 0
    foreach ( group in [first, second, third] )
    {
        if ( group == null || group < 0 || group > 19682 )
            return
        local n = group.tointeger()
        for ( local i = 0; i < 9; i++ )
        {
            decoded[slot] <- codes[n % 3]
            slot++
            n = (n / 3).tointeger()
        }
    }
    // A match can report a different saved profile than the lobby.
    foreach ( index, chosen in uiGlobal.sspChosen )
        decoded[index] <- chosen
    if ( GetActiveLevel() == "mp_lobby" )
        uiGlobal.sspChosen = clone decoded
    uiGlobal.pwStyles = decoded
    local menu = uiGlobal.activeMenu
    if ( menu == null )
        return
    if ( menu == GetMenu( "EditPilotLoadoutMenu" ) )
    {
        if ( !uiGlobal.sspPreview )
            UpdatePilotLoadoutElems( menu, UI_GetCustomPilotLoadout( menu.loadoutIDBeingEdited ) )
        return
    }
    local button = uiGlobal.sspFocus
    if ( button == null || GetFocus() != button || button.GetParentMenu() != menu )
        return
    if ( menu.GetName() == "PilotLoadoutsMenu" )
        OnPilotLoadoutButton_Focused( button )
    else if ( menu.GetName() == "EditPilotLoadoutsMenu" )
        OnEditPilotLoadoutButton_Focused( button )
}
