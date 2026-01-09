-- [[ BRAINROT JOINER & NOTIFIER - SELIWARE EDITION ]]
-- Desenvolvido para máxima performance e estética premium.

local Players = game:GetService("Players")
local TeleportService = game:GetService("TeleportService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer

local cfg = {
    workerUrl = "https://meu-notifier.arthuracos.workers.dev", 
    apiKey = "BAS*%¨DAS*B%¨D&ASB*%D¨&ASB&*D%¨DB&*A%SÄSDB%&*ÄSDB*%¨&DASB*¨&%SDAB*¨&%ASDB%&¨*",
    pollInterval = 0.1, -- Verifica hits a cada 0.1 segundos
    minGeneration = 1000000, -- Valor mínimo (ex: 1M/s) para pular
    notifDuration = 3,
    tpDelay = 0.5
}

-- Variáveis de controle para não notificar o mesmo hit várias vezes
local lastHitId = ""

-- [[ SISTEMA DE UI PREMIUM ]]
-- (Função createNotification permanece igual)

-- [[ LÓGICA DE LISTENER (OUVINTE) ]]
local function pollWorker()
    if game.JobId == "" then return end -- Espera carregar totalmente

    local req = request or http_request or (syn and syn.request)
    if not req then 
        warn(":x: Executor não suporta 'request'!")
        return 
    end

    local success, res = pcall(function()
        return req({
            Url = cfg.workerUrl,
            Method = "GET",
            Headers = {
                ["Authorization"] = cfg.apiKey
            }
        })
    end)

    if success and res.StatusCode == 200 then
        local data = HttpService:JSONDecode(res.Body)
        
        -- Verifica se o hit existe, se não é do server atual, e se atinge o valor mínimo
        if data.jobId and data.jobId ~= game.JobId and (data.val or 0) >= cfg.minGeneration then
            local hitId = data.jobId .. data.name
            
            if hitId ~= lastHitId then
                lastHitId = hitId
                print(":fire: NOVO HIT GLOBAL: " .. data.name .. " (" .. data.fmt .. ")")
                
                -- Notifica o jogador
                createNotification(data.name, data.fmt, data.jobId)
                
                task.wait(cfg.tpDelay)
                
                -- Tenta teleportar
                print(":rocket: Pulando para o servidor do hit...")
                TeleportService:TeleportToPlaceInstance(game.PlaceId, data.jobId, LocalPlayer)
            end
        end
    elseif not success then
        warn(":rotating_light: Erro ao conectar com o Worker:", res)
    end
end

-- Início do Script
if not game:IsLoaded() then game.Loaded:Wait() end
print(":headphones: Seliware Global Listener Iniciado!")

task.spawn(function()
    while true do
        pollWorker()
        task.wait(cfg.pollInterval)
    end
end)
