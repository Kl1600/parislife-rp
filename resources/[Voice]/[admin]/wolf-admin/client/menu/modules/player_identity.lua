PlayerIdentity = {
    menu = nil,
    pending = {},
    target = nil,
}

function PlayerIdentity.setup(menu)
    PlayerIdentity.menu = menu
end

function PlayerIdentity.prepare(player)
    PlayerIdentity.target = player

    PlayerIdentity.pending = {
        firstname = player and player.esx and (player.esx.firstname or player.esx.firstName or player.esx.rp_name) or '',
        lastname  = player and player.esx and (player.esx.lastname  or player.esx.lastName  or '') or '',
        dob       = player and player.esx and (player.esx.dateofbirth or player.esx.dob or '') or '',
        sex       = player and player.esx and (player.esx.sex or '') or '',
        height    = player and player.esx and (player.esx.height or '') or '',
    }

    if PlayerIdentity.target and (
        PlayerIdentity.pending.firstname == '' or
        PlayerIdentity.pending.lastname  == '' or
        PlayerIdentity.pending.dob       == '' or
        PlayerIdentity.pending.sex       == '' or
        PlayerIdentity.pending.height    == ''
    ) then
        TriggerServerEvent('WolfAdmin:player:requestIdentity', PlayerIdentity.target.identifier)
    end
end

-- Le serveur renvoie l’identité complète ici :
RegisterNetEvent('WolfAdmin:player:identityLoaded', function(identifier, data)
    if PlayerIdentity.target and PlayerIdentity.target.identifier == identifier then
        for k,v in pairs(data or {}) do
            PlayerIdentity.pending[k] = v or PlayerIdentity.pending[k]
        end
    end
end)


RegisterNetEvent('WolfAdmin:player:identityUpdated', function(identifier, data)
    if last_player_selected and last_player_selected.identifier == identifier then
        last_player_selected.esx = last_player_selected.esx or {}
        for key, value in pairs(data or {}) do
            last_player_selected.esx[key] = value
        end
        PlayerIdentity.prepare(last_player_selected)
    end
end)

local function editField(key, label)
    local current = PlayerIdentity.pending[key] or ''
    local input = KeyboardInput(label, tostring(current), 50)
    if input then
        PlayerIdentity.pending[key] = input
    end
end


PlayerIdentity.menu = menu_player_identity

function PlayerIdentity.render()
    if not PlayerIdentity.menu then
        return
    end

    RageUI.IsVisible(PlayerIdentity.menu, function()
        if not PlayerIdentity.target then
            RageUI.Separator(Lang['player_identity_no_selection'])
            return
        end

        RageUI.Separator((Lang['player_identity_manage_title']):format(PlayerIdentity.target.name or PlayerIdentity.target.identifier))

        RageUI.Button(Lang['player_identity_firstname'], PlayerIdentity.pending.firstname or '', { RightLabel = PlayerIdentity.pending.firstname or '' }, true, {
            onSelected = function()
                editField('firstname', Lang['player_identity_firstname'])
            end
        })

        RageUI.Button(Lang['player_identity_lastname'], PlayerIdentity.pending.lastname or '', { RightLabel = PlayerIdentity.pending.lastname or '' }, true, {
            onSelected = function()
                editField('lastname', Lang['player_identity_lastname'])
            end
        })

        RageUI.Button(Lang['player_identity_dob'], PlayerIdentity.pending.dob or '', { RightLabel = PlayerIdentity.pending.dob or '' }, true, {
            onSelected = function()
                editField('dob', Lang['player_identity_dob'])
            end
        })

        RageUI.Button(Lang['player_identity_sex'], PlayerIdentity.pending.sex or '', { RightLabel = PlayerIdentity.pending.sex or '' }, true, {
            onSelected = function()
                editField('sex', Lang['player_identity_sex'])
            end
        })

        RageUI.Button(Lang['player_identity_height'], PlayerIdentity.pending.height or '', { RightLabel = tostring(PlayerIdentity.pending.height or '') }, true, {
            onSelected = function()
                editField('height', Lang['player_identity_height'])
            end
        })

        RageUI.Button(Lang['player_identity_save'], nil, {}, true, {
            onSelected = function()
                if PlayerIdentity.target then
                    TriggerServerEvent('WolfAdmin:player:updateIdentity', PlayerIdentity.target.identifier, PlayerIdentity.pending)
                end
            end
        })
    end)
end