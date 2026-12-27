local _ENV = PRLF2_Env('agence') -- PRLF_Core2 : environnement isolé (PRLF_Agence)
ESX = exports.es_extended:getSharedObject()
Cfg_Property.ryze_property_buying = {}
Cfg_Property.ryze_property_buying.menuIsOpen = false

hasCloched = true
findProperties = {}

Cfg_Property.openBuyingMenu = function(propertyID, pNumber)
  RMenu.Add("ryze_property_buying", "main_menu", RageUI.CreateMenu("Maison "..propertyID, "Maison/Appartement"))
  RMenu:Get("ryze_property_buying", "main_menu").Closed = function()
    Cfg_Property.ryze_property_buying.menuIsOpen = false 
  end

  for k, v in pairs(Cfg_Property.ActualityProperty) do
    if v.propertyID == propertyID then
      findProperties = v
    end
  end

  if Cfg_Property.ryze_property_buying.menuIsOpen then
    RageUI.CloseAll()
    Cfg_Property.ryze_property_buying.menuIsOpen = false
  else
    Cfg_Property.ryze_property_buying.menuIsOpen = true
    RageUI.Visible(RMenu:Get("ryze_property_buying", "main_menu"), true)
    Citizen.CreateThread(function()
      while Cfg_Property.ryze_property_buying.menuIsOpen do
        Citizen.Wait(0)

        -- license:244137cd529afc0c1fbf29dce2f9fa05377191e2
        local pos = json.decode(findProperties.pEnterPos) 
        local distance = #(GetEntityCoords(PlayerPedId(), false) - vector3(pos.x, pos.y, pos.z))
        if distance >= 3.0 then
          RageUI.CloseAll()
          Cfg_Property.ryze_property_buying.menuIsOpen = false 
        end


        RageUI.IsVisible(RMenu:Get("ryze_property_buying", "main_menu"), function()

       
          if findProperties.owner ~= nil or findProperties.owner == " " then
            RageUI.Line()
          else
            RageUI.Separator("~b~↓ ~s~Information sur la Propriété ~b~↓")
            RageUI.Separator("~b~ ~s~Aucun propriétaire ~b~")
            RageUI.Line()
            RageUI.Button("Numéro de propriété: ", nil, {RightLabel = "~b~N° "..findProperties.pNumber}, true, {})
            RageUI.Button("Nom de la propriété: ", nil, {RightLabel = "~b~"..findProperties.label}, true, {})
            RageUI.Button("Garage: ", nil, {RightLabel = "~b~"..findProperties.gPlaces.." Emplacements"}, true, {})
            RageUI.Button("Prix: ", nil, {RightLabel = "~g~"..Cfg_Property.main_Menu.propertyList[tonumber(findProperties.pNumber)].price.."€ ~s~/ Semaine"}, true, {})
            RageUI.Button("Capacité du coffre: ", nil, {RightLabel = "~b~"..findProperties.stockCapacity.." Kg"}, true, {})
          end
      end)

      end
    end)

  end
end
PRLF2_Done('agence') -- PRLF_Core2 : fichier chargé jusqu'au bout
