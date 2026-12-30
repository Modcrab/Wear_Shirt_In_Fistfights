// Author: Modcrab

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

@addField(W3PlayerWitcher)
var m_Modcrab_ShouldTryRestoreGloves : bool;

@addField(W3PlayerWitcher)
var m_Modcrab_HasGlovesToRestore : bool;

@addField(W3PlayerWitcher)
var m_Modcrab_GlovesToRestoreItemUniqueId : SItemUniqueId;

@wrapMethod(W3PlayerWitcher)
function OnStartFistfightMinigame()
{
	wrappedMethod();

	m_Modcrab_IsInFistFight = true;
	m_Modcrab_ShouldTryRestoreArmor = true;
	m_Modcrab_ShouldTryRestoreGloves = true;
	Modcrab_ConfigureEquipmentIfNeeded();
}

@wrapMethod(W3PlayerWitcher)
function OnEndFistfightMinigame()
{
	wrappedMethod();

	m_Modcrab_IsInFistFight = false;
	Modcrab_RestoreEquipmentIfNeeded();
}

@addMethod(W3PlayerWitcher)
function Modcrab_OnUnequipPlayerItemsQuestStart( equipItems : bool )
{
	if (!equipItems)
	{
		Modcrab_StoreEquipment();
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
			Modcrab_ConfigureEquipmentIfNeeded();
		}
	}
	else
	{
		if (m_Modcrab_IsInUnequipState)
		{
			m_Modcrab_IsInUnequipState = false;
			Modcrab_RestoreEquipmentIfNeeded();
		}
	}
}

@addMethod(W3PlayerWitcher)
function Modcrab_StoreEquipment()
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

	m_Modcrab_HasGlovesToRestore = false;
	if (inv.GetItemEquippedOnSlot(EES_Gloves, m_Modcrab_GlovesToRestoreItemUniqueId))
	{
		m_Modcrab_HasGlovesToRestore = true;
	}
}

@addMethod(W3PlayerWitcher)
function Modcrab_ConfigureEquipmentIfNeeded()
{
	var configWrapper : CInGameConfigWrapper;
	var player : W3PlayerWitcher;
	var inv : CInventoryComponent;
	var shirtItemUniqueId : SItemUniqueId;

	if (m_Modcrab_IsInFistFight && m_Modcrab_IsInUnequipState)
	{
		configWrapper = theGame.GetInGameConfigWrapper();
		player = GetWitcherPlayer();
		inv = player.GetInventory();

		if (!configWrapper || configWrapper.GetVarValue('modWearShirtInFistfights', 'modWearShirtInFistfightsWearShirt') == "true")
		{
			shirtItemUniqueId = inv.GetItemId('Geralt Shirt');
			if (inv.HasItemById(shirtItemUniqueId))
			{
				player.EquipItem(shirtItemUniqueId);
			}
		}

		if (configWrapper && configWrapper.GetVarValue('modWearShirtInFistfights', 'modWearShirtInFistfightsHideGloves') == "true")
		{
			player.UnequipItemFromSlot(EES_Gloves);
		}
	}
}

@addMethod(W3PlayerWitcher)
function Modcrab_RestoreEquipmentIfNeeded()
{
	if (!m_Modcrab_IsInFistFight && !m_Modcrab_IsInUnequipState)
	{
		if (m_Modcrab_ShouldTryRestoreArmor)
		{
			if (m_Modcrab_HasArmorToRestore)
			{
				thePlayer.EquipItem(m_Modcrab_ArmorToRestoreItemUniqueId);
				m_Modcrab_HasArmorToRestore = false;
			}

			m_Modcrab_ShouldTryRestoreArmor = false;
		}

		if (m_Modcrab_ShouldTryRestoreGloves)
		{
			if (m_Modcrab_HasGlovesToRestore)
			{
				thePlayer.EquipItem(m_Modcrab_GlovesToRestoreItemUniqueId);
				m_Modcrab_HasGlovesToRestore = false;
			}

			m_Modcrab_ShouldTryRestoreGloves = false;
		}
	}
}