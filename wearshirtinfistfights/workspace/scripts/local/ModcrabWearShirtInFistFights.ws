@addField(W3PlayerWitcher)
var m_Modcrab_IsInFistFight : bool;

@addField(W3PlayerWitcher)
var m_Modcrab_IsInUnequipState : bool;

@addField(W3PlayerWitcher)
var m_Modcrab_ShouldTryRestoreArmor : bool;

@addField(W3PlayerWitcher)
var m_Modcrab_HasArmorToRestore : bool;

@addField(W3PlayerWitcher)
var m_Modcrab_ArmorToRestoreItemUniqueId : SItemUniqueId;

@wrapMethod(W3PlayerWitcher)
function OnStartFistfightMinigame()
{
	wrappedMethod();
		
	m_Modcrab_IsInFistFight = true;
	m_Modcrab_ShouldTryRestoreArmor = true;
	Modcrab_EquipShirtIfNeeded();
}

@wrapMethod(W3PlayerWitcher)
function OnEndFistfightMinigame()
{
	wrappedMethod();
		
	m_Modcrab_IsInFistFight = false;
	Modcrab_RestoreArmorIfNeeded();
}

@addMethod(W3PlayerWitcher)
function Modcrab_OnUnequipPlayerItemsQuestStart( equipItems : bool )
{
	if (!equipItems)
	{
		Modcrab_StoreArmor();
	}
}

@addMethod(W3PlayerWitcher)
function Modcrab_OnUnequipPlayerItemsQuestEnd( equipItems : bool )
{
	if (!equipItems)
	{
		if (!m_Modcrab_IsInUnequipState)
		{
			m_Modcrab_IsInUnequipState = true;
			Modcrab_EquipShirtIfNeeded();
		}
	}
	else
	{
		if (m_Modcrab_IsInUnequipState)
		{
			m_Modcrab_IsInUnequipState = false;
			Modcrab_RestoreArmorIfNeeded();
		}
	}
}		

@addMethod(W3PlayerWitcher)
function Modcrab_StoreArmor()
{
	var player : W3PlayerWitcher;
	var inv : CInventoryComponent;
	player = GetWitcherPlayer();
	inv = player.GetInventory();
	
	if (m_Modcrab_IsInUnequipState)
	{
		return;
	}
		
	m_Modcrab_HasArmorToRestore = false;
	if (inv.GetItemEquippedOnSlot(EES_Armor, m_Modcrab_ArmorToRestoreItemUniqueId))
	{
		m_Modcrab_HasArmorToRestore = true;
	}
}

@addMethod(W3PlayerWitcher)
function Modcrab_EquipShirtIfNeeded()
{
	var player : W3PlayerWitcher;
	var inv : CInventoryComponent;
	var shirtItemName : name;
	var shirtItemUniqueId : SItemUniqueId;
	
	if (m_Modcrab_IsInFistFight && m_Modcrab_IsInUnequipState)
	{	
		// if (m_Modcrab_HasArmorToRestore)
		// {
		// 	theGame.GetGuiManager().ShowNotification( "Modcrab: Shirt On, Will Restore" );
		// }
		// else
		// {
		// 	theGame.GetGuiManager().ShowNotification( "Modcrab: Shirt On, Nothing To Restore" );
		// }
		player = GetWitcherPlayer();
		inv = player.GetInventory();
		shirtItemName = 'Geralt Shirt';
		shirtItemUniqueId = inv.GetItemId(shirtItemName);
		if (inv.HasItemById(shirtItemUniqueId))
		{
			thePlayer.EquipItem(shirtItemUniqueId);
		}
	}	
}

@addMethod(W3PlayerWitcher)
function Modcrab_RestoreArmorIfNeeded()
{
	var player : W3PlayerWitcher;
	var inv : CInventoryComponent;
	
	if (m_Modcrab_ShouldTryRestoreArmor && !m_Modcrab_IsInFistFight && !m_Modcrab_IsInUnequipState)
	{	
		player = GetWitcherPlayer();
		inv = player.GetInventory();
		if (m_Modcrab_HasArmorToRestore)
		{
			thePlayer.EquipItem(m_Modcrab_ArmorToRestoreItemUniqueId);
			m_Modcrab_HasArmorToRestore = false;
		}
		m_Modcrab_ShouldTryRestoreArmor = false;
	}
}