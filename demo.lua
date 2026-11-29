-- Visual shell only. Example controls modify their own UI and preferences.
local preferences = Settings.new("InterfaceShell", game:GetService("Players").LocalPlayer.UserId)
local geometry = preferences:Get("geometry", {})
if type(geometry) ~= "table" then geometry = {} end
local language = preferences:Get("language", "PT")
local function tr(pt, en) return language == "PT" and pt or en end
local env = type(getgenv) == "function" and getgenv() or _G
for _, key in ipairs({"StarterBaseDemo", "InterfaceShellDemo"}) do
    if type(env[key]) == "table" and type(env[key].Destroy) == "function" then env[key]:Destroy() end
end
local app = UI.new({Title = "MINHA HUB", Logo = "H", Subtitle = "S E U   P R O J E T O",
    Width = tonumber(geometry.width) or 500, Height = tonumber(geometry.height) or 820, Position = geometry,
    OnGeometry = function(value) preferences:Set("geometry", value) end})
env.InterfaceShellDemo = app
local actions = 0
local function exampleAction(name)
    actions += 1
    app:SetStatus(tostring(name) .. tr(" · exemplo executado: ", " · example executed: ") .. actions, "success")
end
local function option(group, number, icon)
    local key = "example_" .. number
    return group:Toggle(function() return tr("Opção de exemplo ", "Example option ") .. number end,
        preferences:Get(key, false), function(enabled)
            preferences:Set(key, enabled)
            app:SetStatus(tr("Opção ", "Option ") .. number .. (enabled and tr(" ligada · demonstração", " enabled · demo") or tr(" desligada · demonstração", " disabled · demo")), "success")
        end, {Icon = icon or "◆", Description = function() return tr("Altera somente este exemplo visual.", "Only changes this visual example.") end})
end
local first = app:AddTab("tab1", function() return tr("Aba 1", "Tab 1") end, "⚔")
local a = first:Section(function() return tr("CATEGORIA A", "CATEGORY A") end)
option(a, 1, "◇"); option(a, 2, "♧"); option(a, 3, "★")
a:Select(function() return tr("Seletor de exemplo", "Example selector") end,
    {{id = "A", label = "Exemplo A"}, {id = "B", label = "Exemplo B"}, {id = "C", label = "Exemplo C"}}, "A", function(id) exampleAction("Exemplo " .. id) end)
local b = first:Section(function() return tr("CATEGORIA B", "CATEGORY B") end)
option(b, 4, "✦"); option(b, 5, "♜")
local c = first:Section(function() return tr("CATEGORIA C", "CATEGORY C") end, true)
option(c, 6, "☷")

local second = app:AddTab("tab2", function() return tr("Aba 2", "Tab 2") end, "🛡")
local panel = second:Section(function() return tr("PAINEL DE EXEMPLO", "EXAMPLE PANEL") end)
panel:Label(function() return tr("Título de exemplo\nDescrição editável do seu painel.", "Example title\nEditable description for your panel.") end)
panel:Select(function() return tr("Modo de exemplo", "Example mode") end,
    {{id = "1", label = "Exemplo 1"}, {id = "2", label = "Exemplo 2"}}, "1", function(id) exampleAction("Modo " .. id) end)
option(panel, 7, "▷"); option(panel, 8, "↻")
panel:Button(function() return tr("Botão de exemplo", "Example button") end, function() exampleAction(tr("Botão", "Button")) end)

local third = app:AddTab("tab3", function() return tr("Aba 3", "Tab 3") end, "⚒")
local cards = third:Section(function() return tr("ITENS DE EXEMPLO", "EXAMPLE ITEMS") end)
for _, name in ipairs({"A", "B", "C"}) do
    cards:Button("◇  Exemplo " .. name .. "  ›", function()
        app:Choose("Exemplo " .. name, {{id = "1", label = "Primeira opção"}, {id = "2", label = "Segunda opção"}}, "1", function(id) exampleAction(name .. " / " .. id) end)
    end)
end
local fields = third:Section(function() return tr("CAMPOS", "FIELDS") end)
fields:Input(function() return tr("Quantidade de exemplo", "Example quantity") end, "0", function(text) app:SetStatus(tr("Valor informado: ", "Value entered: ") .. text) end)

local fourth = app:AddTab("tab4", function() return tr("Aba 4", "Tab 4") end, "⭐")
local list = fourth:Section(function() return tr("LISTA DE EXEMPLO", "EXAMPLE LIST") end)
option(list, 9, "1"); option(list, 10, "2"); option(list, 11, "3")
list:Button(function() return tr("Limpar contador de exemplos", "Clear example counter") end, function() actions = 0; app:SetStatus(tr("Contador zerado.", "Counter cleared.")) end)

local fifth = app:AddTab("tab5", function() return tr("Aba 5", "Tab 5") end, "↔")
local controls = fifth:Section(function() return tr("CONTROLES", "CONTROLS") end)
controls:Input(function() return tr("Nome de exemplo", "Example name") end, preferences:Get("exampleText", "Exemplo"), function(text)
    preferences:Set("exampleText", text); app:SetStatus(tr("Texto salvo: ", "Text saved: ") .. text:sub(1, 65))
end)
option(controls, 12, "◇")
controls:Button(function() return tr("Confirmar exemplo", "Confirm example") end, function() exampleAction("Confirmar") end)

local sixth = app:AddTab("tab6", function() return tr("Aba 6", "Tab 6") end, "🎁")
local examples = sixth:Section(function() return tr("EXEMPLOS ADICIONAIS", "MORE EXAMPLES") end)
option(examples, 13, "✦"); option(examples, 14, "☆")
examples:Button(function() return tr("Mostrar aviso", "Show warning") end, function()
    app:SetStatus(tr("Aviso de exemplo. Nenhuma ação no jogo.", "Example warning. No gameplay action."), "warning")
end)

local seventh = app:AddTab("tab7", function() return tr("Aba 7", "Tab 7") end, "⚙")
local settings = seventh:Section(function() return tr("AJUSTES DA INTERFACE", "INTERFACE SETTINGS") end)
settings:Select(function() return tr("Idioma", "Language") end, {{id = "PT", label = "Português"}, {id = "EN", label = "English"}}, language, function(id)
    language = id; preferences:Set("language", id); app:RefreshText(); app:SelectTab("tab7"); app:SetStatus(tr("Idioma atualizado.", "Language updated."), "success")
end)
settings:Button(function() return tr("Minimizar", "Minimize") end, function() app:Minimize(true) end)
settings:Label(function() return tr("Arraste pelo cabeçalho e redimensione pelo canto. Right Ctrl minimiza/restaura. Os exemplos não executam ações no jogo.",
    "Drag the header and resize the corner. Right Ctrl minimizes/restores. Examples do not perform gameplay actions.") end, true)
app:SelectTab("tab1")
app:SetStatus(tr("Interface de exemplo · aguardando interação", "Example interface · waiting for interaction"))
return app
