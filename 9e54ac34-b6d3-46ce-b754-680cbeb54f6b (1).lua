-- DaDa: requires a compatible Roblox execution environment.
-- Not a normal Roblox Studio LocalScript. No external UI downloads or feedback webhook.
local env = (type(getgenv) == "function" and getgenv()) or _G
if type(hookmetamethod) ~= "function" or type(newcclosure) ~= "function" or type(checkcaller) ~= "function" then
    warn("DaDa: environment does not support the functions required by the original script.")
    return
end
if env.DaDaStarted then
    if env.DaDaToggle then env.DaDaToggle() end
    return
end
-- Tokyo UI is embedded below. No remote library or asset download is required.
local function createTokyo()
local function makeSignal()
    local handlers = {}
    local signal = {}
    function signal:Connect(callback)
        local connection = {Connected = true}
        function connection:Disconnect()
            if self.Connected then self.Connected = false; handlers[self] = nil end
        end
        handlers[connection] = callback
        return connection
    end
    function signal:Fire(...)
        for connection, callback in pairs(handlers) do
            if connection.Connected then
                local ok, err = pcall(callback, ...)
                if not ok then warn("Tokyo signal: " .. tostring(err)) end
            end
        end
    end
    return signal
end
local startupArgs = {cheatname = "DaDa", gamename = "Prison Life"}


if not game:IsLoaded() then
    game.Loaded:Wait()
end

local function gs(a)
    return game:GetService(a)
end

-- // Variables
local players, http, runservice, inputservice, tweenService, stats, actionservice = gs('Players'), gs('HttpService'), gs('RunService'), gs('UserInputService'), gs('TweenService'), gs('Stats'), gs('ContextActionService')
local localplayer = players.LocalPlayer

local setByConfig = false
local floor, ceil, huge, pi, clamp = math.floor, math.ceil, math.huge, math.pi, math.clamp
local c3new, fromrgb, fromhsv = Color3.new, Color3.fromRGB, Color3.fromHSV
local next, newInstance, newUDim2, newVector2 = next, Instance.new, UDim2.new, Vector2.new
local isexecutorclosure = isexecutorclosure or is_synapse_function or is_sirhurt_closure or iskrnlclosure;
local executor = (
    syn and 'syn' or
    getexecutorname and getexecutorname() or
    'unknown'
)

local library = {
    windows = {};
    indicators = {};
    flags = {};
    options = {};
    connections = {};
    drawings = {};
    instances = {};
    utility = {};
    notifications = {};
    tweens = {};
    theme = {};
    zindexOrder = {
        ['indicator'] = 950;
        ['window'] = 1000;
        ['dropdown'] = 1200;
        ['colorpicker'] = 1100;
        ['watermark'] = 1300;
        ['notification'] = 1400;
        ['cursor'] = 1500;
    },
    stats = {
        ['fps'] = 0;
        ['ping'] = 0;
    };
    images = {
        ["gradientp90"] = "\137\080\078\071\013\010\026\010\000\000\000\013\073\072\068\082\000\000\000\064\000\000\000\064\008\006\000\000\000\170\105\113\222\000\000\000\116\073\068\065\084\120\218\237\211\001\013\000\032\016\003\177\065\112\130\127\141\195\007\223\073\184\116\171\237\205\224\157\036\157\028\096\103\248\008\032\128\000\002\008\032\064\000\023\032\128\000\002\008\032\128\000\002\004\112\001\002\008\032\128\000\002\008\032\064\000\023\032\128\000\002\008\032\128\000\002\004\112\001\002\008\032\128\000\002\008\032\064\000\023\032\128\000\002\008\032\128\000\002\004\112\001\002\008\032\128\000\002\008\032\224\139\061\153\117\038\195\141\185\070\249\000\000\000\000\073\069\078\068\174\066\096\130";
        ["gradientp45"] = "\137\080\078\071\013\010\026\010\000\000\000\013\073\072\068\082\000\000\000\064\000\000\000\064\008\006\000\000\000\170\105\113\222\000\000\001\031\073\068\065\084\120\218\237\154\203\018\130\064\012\004\227\252\138\255\255\141\235\193\162\010\045\031\008\236\186\073\015\039\015\028\108\010\152\073\232\075\107\237\026\247\163\197\227\209\222\252\030\117\238\144\255\035\050\124\068\052\145\225\215\119\000\018\254\249\002\224\224\151\071\000\011\191\220\001\088\248\079\143\000\002\126\107\012\150\133\223\018\131\165\225\191\197\096\121\248\095\222\001\037\225\223\197\032\006\254\085\012\162\224\071\085\225\169\103\013\145\225\123\087\225\020\083\166\200\240\189\170\112\170\253\130\200\240\091\098\176\052\252\153\085\056\237\090\077\100\248\051\170\112\250\133\170\200\240\071\170\112\153\085\186\200\240\123\170\112\185\143\040\034\195\143\136\193\233\007\045\145\225\123\198\096\154\017\091\100\248\030\049\152\110\185\034\050\252\153\049\152\118\173\038\050\252\250\002\216\017\034\194\031\137\193\018\240\123\099\176\012\124\216\017\178\035\100\071\200\142\080\216\017\226\194\255\163\010\219\017\154\173\119\216\017\034\195\143\168\194\118\132\102\159\053\236\008\145\225\195\142\144\029\033\059\066\118\132\200\240\071\171\176\029\161\236\240\123\171\176\029\161\042\240\017\017\055\078\069\112\107\131\236\225\111\000\000\000\000\073\069\078\068\174\066\096\130";
        ["colorhue"] = "\137\080\078\071\013\010\026\010\000\000\000\013\073\072\068\082\000\000\000\064\000\000\000\064\008\006\000\000\000\170\105\113\222\000\000\000\141\073\068\065\084\120\218\237\208\033\014\131\000\016\068\209\095\052\007\128\251\031\014\014\128\007\081\067\192\096\048\237\219\100\179\179\102\196\251\236\181\055\085\115\053\157\118\190\231\109\172\181\090\250\222\107\062\255\189\080\250\176\177\177\173\167\165\067\127\062\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\224\023\230\000\053\159\035\126\168\126\221\122\000\000\000\000\073\069\078\068\174\066\096\130";
        ["colortrans"] = "\137\080\078\071\013\010\026\010\000\000\000\013\073\072\068\082\000\000\000\064\000\000\000\064\008\006\000\000\000\170\105\113\222\000\000\000\142\073\068\065\084\120\218\237\216\177\013\192\032\012\004\064\019\049\027\211\049\017\099\120\033\178\001\169\131\239\091\068\115\178\101\233\219\156\115\199\033\099\140\211\115\172\181\226\207\255\159\040\030\000\000\000\000\000\080\057\045\051\247\205\119\254\235\191\021\000\000\000\000\000\000\133\211\111\191\243\250\000\043\000\000\000\000\000\000\244\001\038\000\000\000\000\000\000\000\208\007\152\000\000\000\000\000\000\000\064\031\096\002\000\000\000\000\000\000\000\125\128\021\000\000\000\000\000\000\250\000\125\128\021\000\000\000\000\000\000\005\243\002\062\164\107\131\146\245\052\147\000\000\000\000\073\069\078\068\174\066\096\130";
    };
    numberStrings = {['Zero'] = 0, ['One'] = 1, ['Two'] = 2, ['Three'] = 3, ['Four'] = 4, ['Five'] = 5, ['Six'] = 6, ['Seven'] = 7, ['Eight'] = 8, ['Nine'] = 9};
    signal = {new = makeSignal};
    open = false;
    opening = false;
    hasInit = false;
    cheatname = startupArgs.cheatname or 'Clanware';
    gamename = startupArgs.gamename or 'Universal';
    fileext = startupArgs.fileext or '.txt';
}

library.themes = {
    {
        name = 'Default',
        theme = {
            ['Accent']                    = fromrgb(124,97,196);
            ['Background']                = fromrgb(5,5,5);
            ['Border']                    = fromrgb(0,0,0);
            ['Border 1']                  = fromrgb(47,47,47);
            ['Border 2']                  = fromrgb(7,7,7);
            ['Border 3']                  = fromrgb(10,10,10);
            ['Primary Text']              = fromrgb(235,235,235);
            ['Group Background']          = fromrgb(7,7,7);
            ['Selected Tab Background']   = fromrgb(12,12,12);
            ['Unselected Tab Background'] = fromrgb(5,5,5);
            ['Selected Tab Text']         = fromrgb(245,245,245);
            ['Unselected Tab Text']       = fromrgb(145,145,145);
            ['Section Background']        = fromrgb(8,8,8);
            ['Option Text 1']             = fromrgb(245,245,245);
            ['Option Text 2']             = fromrgb(195,195,195);
            ['Option Text 3']             = fromrgb(145,145,145);
            ['Option Border 1']           = fromrgb(47,47,47);
            ['Option Border 2']           = fromrgb(0,0,0);
            ['Option Background']         = fromrgb(30,30,30);
            ["Risky Text"]                = fromrgb(175, 21, 21);
            ["Risky Text Enabled"]        = fromrgb(255, 41, 41);
        }
    },
    {
        name = 'Midnight',
        theme = {
            ['Accent']                    = fromrgb(103,89,179);
            ['Background']                = fromrgb(22,22,31);
            ['Border']                    = fromrgb(0,0,0);
            ['Border 1']                  = fromrgb(50,50,50);
            ['Border 2']                  = fromrgb(24,25,37);
            ['Border 3']                  = fromrgb(10,10,10);
            ['Primary Text']              = fromrgb(235,235,235);
            ['Group Background']          = fromrgb(24,25,37);
            ['Selected Tab Background']   = fromrgb(24,25,37);
            ['Unselected Tab Background'] = fromrgb(22,22,31);
            ['Selected Tab Text']         = fromrgb(245,245,245);
            ['Unselected Tab Text']       = fromrgb(145,145,145);
            ['Section Background']        = fromrgb(22,22,31);
            ['Option Text 1']             = fromrgb(245,245,245);
            ['Option Text 2']             = fromrgb(195,195,195);
            ['Option Text 3']             = fromrgb(145,145,145);
            ['Option Border 1']           = fromrgb(50,50,50);
            ['Option Border 2']           = fromrgb(0,0,0);
            ['Option Background']         = fromrgb(24,25,37);
            ["Risky Text"]                = fromrgb(175, 21, 21);
            ["Risky Text Enabled"]        = fromrgb(255, 41, 41);
        }
    },
    {
        name = 'Nekocheat',
        theme = {
            ["Accent"]                    = fromrgb(226, 30, 112);
            ["Background"]                = fromrgb(18,18,18);
            ["Border"]                    = fromrgb(0,0,0);
            ["Border 1"]                  = fromrgb(60,60,60);
            ["Border 2"]                  = fromrgb(18,18,18);
            ["Border 3"]                  = fromrgb(10,10,10);
            ["Primary Text"]              = fromrgb(255,255,255);
            ["Group Background"]          = fromrgb(18,18,18);
            ["Selected Tab Background"]   = fromrgb(18,18,18);
            ["Unselected Tab Background"] = fromrgb(18,18,18);
            ["Selected Tab Text"]         = fromrgb(245,245,245);
            ["Unselected Tab Text"]       = fromrgb(145,145,145);
            ["Section Background"]        = fromrgb(18,18,18);
            ["Option Text 1"]             = fromrgb(255,255,255);
            ["Option Text 2"]             = fromrgb(255,255,255);
            ["Option Text 3"]             = fromrgb(255,255,255);
            ["Option Border 1"]           = fromrgb(50,50,50);
            ["Option Border 2"]           = fromrgb(0,0,0);
            ["Option Background"]         = fromrgb(23,23,23);
            ["Risky Text"]                = fromrgb(175, 21, 21);
            ["Risky Text Enabled"]        = fromrgb(255, 41, 41);
        }
    },
    {
        name = 'Nekocheat Blue',
        theme = {
            ["Accent"]                    = fromrgb(0, 247, 255);
            ["Background"]                = fromrgb(18,18,18);
            ["Border"]                    = fromrgb(0,0,0);
            ["Border 1"]                  = fromrgb(60,60,60);
            ["Border 2"]                  = fromrgb(18,18,18);
            ["Border 3"]                  = fromrgb(10,10,10);
            ["Primary Text"]              = fromrgb(255,255,255);
            ["Group Background"]          = fromrgb(18,18,18);
            ["Selected Tab Background"]   = fromrgb(18,18,18);
            ["Unselected Tab Background"] = fromrgb(18,18,18);
            ["Selected Tab Text"]         = fromrgb(245,245,245);
            ["Unselected Tab Text"]       = fromrgb(145,145,145);
            ["Section Background"]        = fromrgb(18,18,18);
            ["Option Text 1"]             = fromrgb(255,255,255);
            ["Option Text 2"]             = fromrgb(255,255,255);
            ["Option Text 3"]             = fromrgb(255,255,255);
            ["Option Border 1"]           = fromrgb(50,50,50);
            ["Option Border 2"]           = fromrgb(0,0,0);
            ["Option Background"]         = fromrgb(23,23,23);
            ["Risky Text"]                = fromrgb(175, 21, 21);
            ["Risky Text Enabled"]        = fromrgb(255, 41, 41);
        }
    },
    {
        name = 'Fatality',
        theme = {
            ['Accent']                    = fromrgb(197,7,83);
            ['Background']                = fromrgb(25,19,53);
            ['Border']                    = fromrgb(0,0,0);
            ['Border 1']                  = fromrgb(60,53,93);
            ['Border 2']                  = fromrgb(29,23,66);
            ['Border 3']                  = fromrgb(10,10,10);
            ['Primary Text']              = fromrgb(235,235,235);
            ['Group Background']          = fromrgb(29,23,66);
            ['Selected Tab Background']   = fromrgb(29,23,66);
            ['Unselected Tab Background'] = fromrgb(25,19,53);
            ['Selected Tab Text']         = fromrgb(245,245,245);
            ['Unselected Tab Text']       = fromrgb(145,145,145);
            ['Section Background']        = fromrgb(25,19,53);
            ['Option Text 1']             = fromrgb(245,245,245);
            ['Option Text 2']             = fromrgb(195,195,195);
            ['Option Text 3']             = fromrgb(145,145,145);
            ['Option Border 1']           = fromrgb(60,53,93);
            ['Option Border 2']           = fromrgb(0,0,0);
            ['Option Background']         = fromrgb(29,23,66);
            ["Risky Text"]                = fromrgb(175, 21, 21);
            ["Risky Text Enabled"]        = fromrgb(255, 41, 41);
        }
    },
    {
        name = 'Gamesense',
        theme = {
            ['Accent']                    = fromrgb(147,184,26);
            ['Background']                = fromrgb(17,17,17);
            ['Border']                    = fromrgb(0,0,0);
            ['Border 1']                  = fromrgb(47,47,47);
            ['Border 2']                  = fromrgb(17,17,17);
            ['Border 3']                  = fromrgb(10,10,10);
            ['Primary Text']              = fromrgb(235,235,235);
            ['Group Background']          = fromrgb(17,17,17);
            ['Selected Tab Background']   = fromrgb(17,17,17);
            ['Unselected Tab Background'] = fromrgb(17,17,17);
            ['Selected Tab Text']         = fromrgb(245,245,245);
            ['Unselected Tab Text']       = fromrgb(145,145,145);
            ['Section Background']        = fromrgb(17,17,17);
            ['Option Text 1']             = fromrgb(245,245,245);
            ['Option Text 2']             = fromrgb(195,195,195);
            ['Option Text 3']             = fromrgb(145,145,145);
            ['Option Border 1']           = fromrgb(47,47,47);
            ['Option Border 2']           = fromrgb(0,0,0);
            ['Option Background']         = fromrgb(35,35,35);
            ["Risky Text"]                = fromrgb(175, 21, 21);
            ["Risky Text Enabled"]        = fromrgb(255, 41, 41);
        }
    },
    {
        name = 'Twitch',
        theme = {
            ['Accent']                    = fromrgb(169,112,255);
            ['Background']                = fromrgb(14,14,14);
            ['Border']                    = fromrgb(0,0,0);
            ['Border 1']                  = fromrgb(45,45,45);
            ['Border 2']                  = fromrgb(31,31,35);
            ['Border 3']                  = fromrgb(10,10,10);
            ['Primary Text']              = fromrgb(235,235,235);
            ['Group Background']          = fromrgb(31,31,35);
            ['Selected Tab Background']   = fromrgb(31,31,35);
            ['Unselected Tab Background'] = fromrgb(17,17,17);
            ['Selected Tab Text']         = fromrgb(225,225,225);
            ['Unselected Tab Text']       = fromrgb(160,170,175);
            ['Section Background']        = fromrgb(17,17,17);
            ['Option Text 1']             = fromrgb(245,245,245);
            ['Option Text 2']             = fromrgb(195,195,195);
            ['Option Text 3']             = fromrgb(145,145,145);
            ['Option Border 1']           = fromrgb(45,45,45);
            ['Option Border 2']           = fromrgb(0,0,0);
            ['Option Background']         = fromrgb(24,24,27);
            ["Risky Text"]                = fromrgb(175, 21, 21);
            ["Risky Text Enabled"]        = fromrgb(255, 41, 41);
        }
    }
}

local blacklistedKeys = {
    Enum.KeyCode.Unknown,
    Enum.KeyCode.W,
    Enum.KeyCode.A,
    Enum.KeyCode.S,
    Enum.KeyCode.D,
    Enum.KeyCode.Slash,
    Enum.KeyCode.Tab,
    Enum.KeyCode.Escape
}

local whitelistedBoxKeys = {
    Enum.KeyCode.Zero,
    Enum.KeyCode.One,
    Enum.KeyCode.Two,
    Enum.KeyCode.Three,
    Enum.KeyCode.Four,
    Enum.KeyCode.Five,
    Enum.KeyCode.Six,
    Enum.KeyCode.Seven,
    Enum.KeyCode.Eight,
    Enum.KeyCode.Nine
}

local keyNames = {
    [Enum.KeyCode.LeftControl] = 'LCTRL';
    [Enum.KeyCode.RightControl] = 'RCTRL';
    [Enum.KeyCode.LeftShift] = 'LSHIFT';
    [Enum.KeyCode.RightShift] = 'RSHIFT';
    [Enum.UserInputType.MouseButton1] = 'MB1';
    [Enum.UserInputType.MouseButton2] = 'MB2';
    [Enum.UserInputType.MouseButton3] = 'MB3';
}

library.button1down = library.signal.new()
library.button1up   = library.signal.new()
library.mousemove   = library.signal.new()
library.unloaded    = library.signal.new();

local button1down, button1up, mousemove = library.button1down, library.button1up, library.mousemove
local mb1down = false;
local activeTouch = nil
local touchGesture = nil -- Content touches wait for tap / horizontal drag / vertical swipe.
-- Use the normal GUI inset for touch coordinates; no calibration overlay.
local function pointerPosition()
    if activeTouch then
        local raw = Vector2.new(activeTouch.Position.X, activeTouch.Position.Y)
        local ok, inset = pcall(function() return game:GetService("GuiService"):GetGuiInset() end)
        return raw + ((ok and inset) or Vector2.new(0, 0))
    end
    -- GetMouseLocation is already in screen coordinates; leave PC mouse unchanged.
    return inputservice:GetMouseLocation()
end

local utility = library.utility
do

    function utility:Connection(signal, func)
        local c = signal:Connect(func)
        table.insert(library.connections, c)
        return c
    end

    function utility:Instance(class, properties)
        local inst = newInstance(class)
        for prop, val in next, properties or {} do
            local s,e = pcall(function()
                inst[prop] = val
            end)
            if not s then
                warn(e)
            end
        end
        return inst
    end

    function utility:HasProperty(obj, prop)
        return ({(pcall(function() local a = obj[prop] end))})[1]
    end

    function utility:ToRGB(c3)
        return c3.R*255,c3.G*255,c3.B*255
    end

    function utility:AddRGB(a,b)
        local r1,g1,b1 = self:ToRGB(a);
        local r2,g2,b2 = self:ToRGB(b);
        return fromrgb(clamp(r1+r2,0,255),clamp(g1+g2,0,255),clamp(b1+b2,0,255))
    end

    function utility:ConvertNumberRange(val,oldmin,oldmax,newmin,newmax)
        return (((val - oldmin) * (newmax - newmin)) / (oldmax - oldmin)) + newmin
    end

    function utility:UDim2ToVector2(udim2, vector2)
        local x,y
        x = udim2.X.Offset + self:ConvertNumberRange(udim2.X.Scale,0,1,0,vector2.X)
        y = udim2.Y.Offset + self:ConvertNumberRange(udim2.Y.Scale,0,1,0,vector2.Y)
        return newVector2(x,y)
    end

    function utility:Lerp(a,b,c)
        return a + (b-a) * c
    end

    function utility:Tween(obj, prop, val, time, direction, style)
        if self:HasProperty(obj, prop) then
            if library.tweens[obj] then
                if library.tweens[obj][prop] then
                    library.tweens[obj][prop]:Cancel()
                end
            end

            local startVal = obj[prop];
            local a = 0;
            local tween = {
                Completed = library.signal.new();
            };

            library.tweens[obj] = library.tweens[obj] or {};
            library.tweens[obj][prop] = tween;

            tween.Connection = self:Connection(runservice.RenderStepped, function(dt)
                a = a + (dt / time);
                if a >= 1 or obj == nil then
                    tween:Cancel();
                end
                pcall(function()
                    local progress = tweenService:GetValue(a, style or Enum.EasingStyle.Linear, direction or Enum.EasingDirection.In)
                    local newVal
                    if typeof(startVal) == 'number' then
                        newVal = utility:Lerp(startVal, val, progress);
                    else
                        newVal = startVal:Lerp(val, progress);
                    end
                    obj[prop] = newVal;
                end)
            end)

            function tween:Cancel()
                tween.Connection:Disconnect();
                tween.Completed:Fire();
                table.clear(tween);
                library.tweens[obj][prop] = nil;
            end
            
            return tween;
        else
            warn('unable to tween: invalid property '..tostring(prop)..' for object '..tostring(obj))
        end
    end

    function utility:DetectTableChange(indexcallback,newindexcallback)
        if indexcallback == nil then
            warn('DetectTableChange: Argument #1 (indexcallback) is nil, function may not work as expected.')
        elseif newindexcallback == nil then
            warn('DetectTableChange: Argument #2 (newindexcallback) is nil, function may not work as expected.')
        end
        local proxy = newproxy(true);
        local mt = getmetatable(proxy);
        mt.__index = indexcallback
        mt.__newindex = newindexcallback
        return proxy
    end

    function utility:MouseOver(obj)
        local mousePos = pointerPosition();
        local x1 = obj.Position.X
        local y1 = obj.Position.Y
        local x2 = x1 + obj.Size.X
        local y2 = y1 + obj.Size.Y
        return (mousePos.X >= x1 and mousePos.Y >= y1 and mousePos.X <= x2 and mousePos.Y <= y2)
    end

    function utility:GetHoverObject()
        local objects = {}
        for i,v in next, library.drawings do
            if v.Object.Visible and v.Class == 'Square' and self:MouseOver(v.Object) then
                table.insert(objects,v.Object)
            end
        end
        table.sort(objects,function(a,b)
            return a.ZIndex > b.ZIndex
        end)
        return objects[1]
    end

    function utility:Draw(class, properties)
        local blacklistedProperties = {'Object','Children','Class'}
        local drawing = {
            Object = Drawing.new(class);
            Children = {};
            ThemeColor = '';
            OutlineThemeColor = '';
            ThemeColorOffset = 0;
            OutlineThemeColorOffset = 0;
            Parent = nil;
            Size = newUDim2(0,0,0,0);
            Position = newUDim2(0,0,0,0);
            AbsoluteSize = newVector2(0,0);
            AbsolutePosition = newVector2(0,0);
            ClipContainer = false;
            RoundInset = false; -- inset for the horizontal strips of a rounded bar
            EffectiveVisible = true;
            Hover = false;
            Visible = true;
            MouseButton1Down = library.signal.new();
            MouseButton2Down = library.signal.new();
            MouseButton1Up = library.signal.new();
            MouseButton2Up = library.signal.new();
            MouseEnter = library.signal.new();
            MouseLeave = library.signal.new();
            Class = class;
        }

        -- Drawing objects do not support ClipsDescendants. Keep an unclipped
        -- layout rectangle for children, then clip only the rendered rectangle.
        function drawing:Update()
            local parent = drawing.Parent ~= nil and library.drawings[drawing.Parent.Object] or nil
            local parentSize, parentPos, parentVis = workspace.CurrentCamera.ViewportSize, Vector2.new(0, 0), true
            if parent then
                parentSize = parent.Class == 'Text' and parent.Object.TextBounds or parent.AbsoluteSize
                parentPos = parent.AbsolutePosition
                parentVis = parent.EffectiveVisible
            end
            local size = drawing.AbsoluteSize
            if drawing.Class == 'Square' or drawing.Class == 'Image' then
                size = typeof(drawing.Size) == 'Vector2' and drawing.Size or utility:UDim2ToVector2(drawing.Size, parentSize)
                if drawing.RoundInset ~= false then
                    local inset = math.min(drawing.RoundInset, math.max(0, parentSize.X / 2))
                    size = Vector2.new(math.max(0, parentSize.X - 2 * inset), size.Y)
                end
                drawing.AbsoluteSize = size
            end
            local pos = drawing.AbsolutePosition
            if drawing.Class == 'Square' or drawing.Class == 'Image' or drawing.Class == 'Circle' or drawing.Class == 'Text' then
                pos = parentPos + (typeof(drawing.Position) == 'Vector2' and drawing.Position or utility:UDim2ToVector2(drawing.Position, parentSize))
                if drawing.RoundInset ~= false then
                    pos = pos + Vector2.new(math.min(drawing.RoundInset, math.max(0, parentSize.X / 2)), 0)
                end
                drawing.AbsolutePosition = pos
            end
            drawing.EffectiveVisible = parentVis and drawing.Visible or false
            drawing.ActiveClip = drawing.ClipContainer or (parent and parent.ActiveClip)
            local visible = drawing.EffectiveVisible
            if drawing.RoundInset ~= false and size.X <= 0 then visible = false end
            local clip = drawing.ActiveClip
            if visible and clip then
                local cp, cs = clip.AbsolutePosition, clip.AbsoluteSize
                if drawing.Class == 'Square' then
                    local x1, y1 = math.max(pos.X, cp.X), math.max(pos.Y, cp.Y)
                    local x2, y2 = math.min(pos.X + size.X, cp.X + cs.X), math.min(pos.Y + size.Y, cp.Y + cs.Y)
                    visible = x2 > x1 and y2 > y1
                    if visible then
                        drawing.Object.Position = Vector2.new(x1, y1)
                        drawing.Object.Size = Vector2.new(x2 - x1, y2 - y1)
                    end
                elseif drawing.Class == 'Image' then
                    visible = pos.X >= cp.X and pos.Y >= cp.Y and pos.X + size.X <= cp.X + cs.X and pos.Y + size.Y <= cp.Y + cs.Y
                elseif drawing.Class == 'Circle' then
                    local radius = drawing.Object.Radius
                    visible = pos.X - radius >= cp.X and pos.Y - radius >= cp.Y
                        and pos.X + radius <= cp.X + cs.X and pos.Y + radius <= cp.Y + cs.Y
                elseif drawing.Class == 'Text' then
                    local bounds = drawing.Object.TextBounds
                    local left = pos.X - (drawing.Object.Center and bounds.X / 2 or 0)
                    visible = left >= cp.X and pos.Y >= cp.Y and left + bounds.X <= cp.X + cs.X and pos.Y + bounds.Y <= cp.Y + cs.Y
                end
            end
            if drawing.Class == 'Square' or drawing.Class == 'Image' then
                if not clip or drawing.Class == 'Image' or not visible then
                    drawing.Object.Position, drawing.Object.Size = pos, size
                end
            elseif drawing.Class == 'Text' or drawing.Class == 'Circle' then
                drawing.Object.Position = pos
            end
            drawing.Object.Visible = visible
            drawing:UpdateChildren()
        end

        function drawing:UpdateChildren()
            for i,v in next, drawing.Children do
                v:Update()
            end
        end

        function drawing:GetDescendants()
            local descendants = {};
            local function a(t)
                for _,v in next, t.Children do
                    table.insert(descendants, v);
                    a(v)
                end
            end
            a(self)
            return descendants;
        end

        library.drawings[drawing.Object] = drawing

        -- this is really stupid lol
        local proxy = utility:DetectTableChange(
        function(obj,i)
            return drawing[i] == nil and drawing.Object[i] or drawing[i]
        end,
        function(obj,i,v)
            if not table.find(blacklistedProperties,i) then

                local lastval = drawing[i]

                if i == 'Size' and (class == 'Square' or class == 'Image') then
                    drawing.Object.Size = utility:UDim2ToVector2(v,drawing.Parent == nil and workspace.CurrentCamera.ViewportSize or drawing.Parent.Object.Size);
                    drawing.AbsoluteSize = drawing.Object.Size;
                elseif i == 'Position' and (class == 'Square' or class == 'Image' or class == 'Text') then
                    drawing.Object.Position =  utility:UDim2ToVector2(v,drawing.Parent == nil and newVector2(0,0) or drawing.Parent.Object.Position);
                    drawing.AbsolutePosition = drawing.Object.Position;
                elseif i == 'Parent' then
                    if drawing.Parent ~= nil then
                        drawing.Parent.Children[drawing] = nil
                    end
                    if v ~= nil then
                        table.insert(v.Children,drawing)
                    end
                elseif i == 'Visible' then
                    drawing.Visible = v
                elseif i == 'Font' and v == 2 and executor == 'ScriptWare' then
                    v = 1
                end

                pcall(function()
                    drawing.Object[i] = v
                end)
                if drawing[i] ~= nil or i == 'Parent' then
                    drawing[i] = v
                end

                if table.find({'Size','Position','Position','Visible','Parent'},i) then
                    drawing:Update()
                end
                if table.find({'ThemeColor','OutlineThemeColor','ThemeColorOffset','OutlineThemeColorOffset'},i) and lastval ~= v then
                    library.UpdateThemeColors()
                end

            end
        end)

        function drawing:Remove()
            for i,v in next, self.Children do
                v:Remove();
            end

            if drawing.Parent then
                drawing.Parent.Children[drawing.Object] = nil;
            end

            library.drawings[drawing.Object] = nil;
            drawing.Object:Remove();
            table.clear(drawing);

        end

        properties = typeof(properties) == 'table' and properties or {}

        if class == 'Square' and properties.Filled == nil then
            properties.Filled = true;
        end

        if properties.Visible == nil then
            properties.Visible = true;
        end

        for i,v in next, properties do
            proxy[i] = v
        end

        drawing:Update()
        return proxy
    end
end

library.utility = utility

function library:Unload()
    library.unloaded:Fire();
    for _,c in next, self.connections do
        c:Disconnect()
    end
    for obj in next, self.drawings do
        obj:Remove()
    end
    table.clear(self.drawings)
end

function library:init()
    if self.hasInit then
        return
    end

    local tooltipObjects = {};


    function self:SetTheme(theme)
        for i,v in next, theme do
            self.theme[i] = v;
        end
        self.UpdateThemeColors();
    end

    function self:GetConfig(name)
        if isfile(self.cheatname..'/'..self.gamename..'/configs/'..name..self.fileext) then
            return readfile(self.cheatname..'/'..self.gamename..'/configs/'..name..self.fileext);
        end
    end

    function self:LoadConfig(name)
        local cfg = self:GetConfig(name)
        if not cfg then
            self:SendNotification('Error loading config: Config does not exist. ('..tostring(name)..')', 5, c3new(1,0,0));
            return
        end

        local s,e = pcall(function()
            setByConfig = true
            for flag,value in next, http:JSONDecode(cfg) do
                local option = library.options[flag]
                if option ~= nil then
                    if option.class == 'toggle' then
                        option:SetState(value == nil and false or (value == 1 and true or false));
                    elseif option.class == 'slider' then
                        option:SetValue(value == nil and 0 or value)
                    elseif option.class == 'bind' then
                        option:SetBind(value == nil and 'none' or (utility:HasProperty(Enum.KeyCode, value) and Enum.KeyCode[value] or Enum.UserInputType[value]));
                    elseif option.class == 'color' then
                        option:SetColor(value == nil and c3new(1,1,1) or c3new(value[1], value[2], value[3]));
                        option:SetTrans(value == nil and 1 or value[4]);
                    elseif option.class == 'list' then
                        option:Select(value == nil and '' or value);
                    elseif option.class == 'box' then
                        option:SetInput(value == nil and '' or value)
                    end
                end
            end
            setByConfig = false
        end)

        if s then
            self:SendNotification('Successfully loaded config: '..name, 5, c3new(0,1,0));
        else
            self:SendNotification('Error loading config: '..tostring(e)..'. ('..tostring(name)..')', 5, c3new(1,0,0));
        end
    end

    function self:SaveConfig(name)
        if not self:GetConfig(name) then
            self:SendNotification('Error saving config: Config does not exist. ('..tostring(name)..')', 5, c3new(1,0,0));
            return
        end

        local s,e = pcall(function()
            local cfg = {};
            for flag,option in next, self.options do
                if option.class == 'toggle' then
                    cfg[flag] = option.state and 1 or 0;
                elseif option.class == 'slider' then
                    cfg[flag] = option.value;
                elseif option.class == 'bind' then
                    cfg[flag] = option.bind.Name;
                elseif option.class == 'color' then
                    cfg[flag] = {
                        option.color.r,
                        option.color.g,
                        option.color.b,
                        option.trans,
                    }
                elseif option.class == 'list' then
                    cfg[flag] = option.selected;
                elseif option.class == 'box' then
                    cfg[flag] = option.input
                end
            end
            writefile(self.cheatname..'/'..self.gamename..'/configs/'..name..self.fileext, http:JSONEncode(cfg));
        end)

        if s then
            self:SendNotification('Successfully saved config: '..name, 5, c3new(0,1,0));
        else
            self:SendNotification('Error saving config: '..tostring(e)..'. ('..tostring(name)..')', 5, c3new(1,0,0));
        end
    end


    self.cursor1 = utility:Draw('Triangle', {Filled = true, Color = fromrgb(255,255,255), ZIndex = self.zindexOrder.cursor});
    self.cursor2 = utility:Draw('Triangle', {Filled = true, Color = fromrgb(85,85,85), self.zindexOrder.cursor-1});
    local function updateCursor()
        self.cursor1.Visible = self.open and not (inputservice.TouchEnabled and not inputservice.MouseEnabled)
        self.cursor2.Visible = self.cursor1.Visible
        if self.cursor1.Visible then
            local pos = pointerPosition();
            self.cursor1.PointA = pos;
            self.cursor1.PointB = pos + newVector2(16,5);
            self.cursor1.PointC = pos + newVector2(5,16);
            self.cursor2.PointA = self.cursor1.PointA + newVector2(0, 0)
            self.cursor2.PointB = self.cursor1.PointB + newVector2(1, 1)
            self.cursor2.PointC = self.cursor1.PointC + newVector2(1, 1)
        end
    end

    local screenGui = Instance.new('ScreenGui');
    if syn and syn.protect_gui then syn.protect_gui(screenGui); end
    screenGui.Parent = game:GetService('CoreGui');
    screenGui.Enabled = true;
    -- Drawing UI listens globally; a fullscreen modal would block game controls.
    utility:Connection(library.unloaded, function()
        screenGui:Destroy()
    end)

    local function pressPointer(target)
        mb1down = true
        button1down:Fire()
        if target and target.Object and target.Object.Visible then
            target.MouseButton1Down:Fire(pointerPosition())
        end
        if library.draggingSlider then
            local slider = library.draggingSlider
            local rel = pointerPosition() - slider.objects.background.Object.Position
            slider:SetValue(utility:ConvertNumberRange(rel.X, 0,
                slider.objects.background.Object.Size.X, slider.min, slider.max))
        end
    end

    utility:Connection(inputservice.InputBegan, function(input, gpe)
        if self.hasInit and library.open and input.UserInputType == Enum.UserInputType.Touch and not activeTouch then
            -- Only claim touches over Drawing UI. A joystick/camera touch that
            -- begins elsewhere must never become the menu's active pointer.
            activeTouch = input
            if not utility:GetHoverObject() then activeTouch = nil end
        end
        if self.hasInit then
            if input.KeyCode == self.toggleKey and not library.opening and not gpe then
                self:SetOpen(not self.open)
                task.spawn(function()
                    library.opening = true;
                    task.wait(.15);
                    library.opening = false;
                end)
            end
            if library.open then
                local hoverObj = utility:GetHoverObject();
                local hoverObjData = library.drawings[hoverObj];
                if input.UserInputType == Enum.UserInputType.MouseButton1 or input == activeTouch then
                    local contentWindow
                    if input == activeTouch and hoverObj and hoverObj.ZIndex < library.zindexOrder.window + 60 then
                        for _, candidate in ipairs(library.windows) do
                            if candidate.open and candidate.selectedTab
                                and utility:MouseOver(candidate.objects.groupBackground.Object) then
                                contentWindow = candidate
                                break
                            end
                        end
                    end
                    if contentWindow then
                        touchGesture = {start = pointerPosition(), last = pointerPosition(),
                            target = hoverObjData, tab = contentWindow.selectedTab, mode = 'pending'}
                        touchGesture.tab.scrollTarget = nil
                    else
                        pressPointer(hoverObjData)
                    end

                elseif input.UserInputType == Enum.UserInputType.MouseButton2 then
                    if hoverObj and hoverObjData then
                        hoverObjData.MouseButton2Down:Fire(pointerPosition())
                    end
                end
            end
        end
    end)

    utility:Connection(inputservice.InputEnded, function(input, gpe)
        if self.hasInit and library.open then
            local hoverObj = utility:GetHoverObject();
            local hoverObjData = library.drawings[hoverObj];

            if input.UserInputType == Enum.UserInputType.MouseButton1 or input == activeTouch then
                if input == activeTouch and touchGesture then
                    local gesture = touchGesture
                    local travel = pointerPosition() - gesture.start
                    if gesture.mode == 'pending' and travel.Magnitude < 9 then
                        pressPointer(gesture.target)
                    end
                    touchGesture = nil
                end
                mb1down = false;
                button1up:Fire();
                if hoverObj and hoverObjData then
                    hoverObjData.MouseButton1Up:Fire(pointerPosition())
                end
            elseif input.UserInputType == Enum.UserInputType.MouseButton2 then
                if hoverObj and hoverObjData then
                    hoverObjData.MouseButton2Up:Fire(pointerPosition())
                end
            end
        end
        if input == activeTouch then
            activeTouch = nil
            mb1down = false
            if not library.open then button1up:Fire() end
        end
    end)

    utility:Connection(inputservice.InputChanged, function(input, gpe)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input == activeTouch then
            if library.open then
                if input == activeTouch and touchGesture then
                    local gesture = touchGesture
                    local pos = pointerPosition()
                    local travel = pos - gesture.start
                    if gesture.mode == 'pending' and travel.Magnitude >= 9 then
                        if math.abs(travel.Y) >= math.abs(travel.X) then
                            gesture.mode = 'scroll'
                        else
                            gesture.mode = 'control'
                            pressPointer(gesture.target)
                        end
                    end
                    if gesture.mode == 'scroll' then
                        gesture.tab:Scroll(gesture.last.Y - pos.Y)
                    end
                    gesture.last = pos
                    if gesture.mode ~= 'control' then return end
                end
                mousemove:Fire(pointerPosition());
                updateCursor();

                if library.CurrentTooltip ~= nil then
                    local mousePos = pointerPosition()
                    tooltipObjects.background.Position = UDim2.new(0,mousePos.X + 15,0,mousePos.Y + 15)
                    tooltipObjects.background.Size = UDim2.new(0,tooltipObjects.text.TextBounds.X + 6 + (library.CurrentTooltip.risky and 60 or 0),0,tooltipObjects.text.TextBounds.Y + 2)
                end

                local hoverObj = utility:GetHoverObject();
                for _,v in next, library.drawings do
                    local hover = hoverObj == v.Object;
                    if hover and not v.Hover then
                        v.Hover = true;
                        v.MouseEnter:Fire(pointerPosition());
                    elseif not hover and v.Hover then
                        v.Hover = false;
                        v.MouseLeave:Fire(pointerPosition());
                    end
                end

                if mb1down then

                    -- // Update Sliders Drag
                    if library.draggingSlider ~= nil then
                        local rel = pointerPosition() - library.draggingSlider.objects.background.Object.Position;
                        local val = utility:ConvertNumberRange(rel.X, 0 , library.draggingSlider.objects.background.Object.Size.X, library.draggingSlider.min, library.draggingSlider.max);
                        library.draggingSlider:SetValue(val)
                    end

                end
            end
        end
    end)
    
    function self:SetOpen(bool)
        self.open = bool;
        screenGui.Enabled = bool;

        -- Do not freeze the player's movement while the menu is open.
        actionservice:UnbindAction('FreezeMovement');
        if not bool and activeTouch then
            touchGesture = nil
            activeTouch = nil
            mb1down = false
            button1up:Fire()
        end

        updateCursor();
        for _,window in next, self.windows do
            window:SetOpen(bool);
        end

        library.CurrentTooltip = nil;
        tooltipObjects.background.Visible = false
    end

    function self.UpdateThemeColors()
        for _,v in next, library.drawings do
            if v.ThemeColor and library.theme[v.ThemeColor] then
                v.Object.Color = utility:AddRGB(library.theme[v.ThemeColor],fromrgb(v.ThemeColorOffset,v.ThemeColorOffset,v.ThemeColorOffset))
            end
            if v.ThemeColorOutline and library.theme[v.ThemeColorOutline] then
                v.Object.OutlineColor = utility:AddRGB(library.theme[v.ThemeColorOutline],fromrgb(v.OutlineThemeColorOffset,v.OutlineThemeColorOffset,v.OutlineThemeColorOffset))
            end
        end
    end

    function self:SendNotification(message, time, color)
        time = time or 5
        if typeof(message) ~= 'string' then
            return error(string.format('invalid message type, got %s, expected string', typeof(message)))
        elseif typeof(time) ~= 'number' then
            return error(string.format('invalid time type, got %s, expected number', typeof(time)))
        elseif color ~= nil and typeof(color) ~= 'Color3' then
            return error(string.format('invalid color type, got %s, expected color3', typeof(time)))
        end

        local notification = {};

        self.notifications[notification] = true

        do
            local objs = notification;
            local z = self.zindexOrder.notification;

            notification.holder = utility:Draw('Square', {
                Position = newUDim2(0, 0, 0, 75);
                Transparency = 0;
            })
            
            notification.background = utility:Draw('Square', {
                Size = newUDim2(1,0,1,0);
                Position = newUDim2(0, -500, 0, 0);
                Parent = notification.holder;
                ThemeColor = 'Background';
                ZIndex = z;
            })

            notification.border1 = utility:Draw('Square', {
                Size = newUDim2(1,2,1,2);
                Position = newUDim2(0,-1,0,-1);
                ThemeColor = 'Border 2';
                Parent = notification.background;
                ZIndex = z-1;
            })

            objs.border2 = utility:Draw('Square', {
                Size = newUDim2(1,2,1,2);
                Position = newUDim2(0,-1,0,-1);
                ThemeColor = 'Border 3';
                Parent = objs.border1;
                ZIndex = z-2;
            })

            notification.gradient = utility:Draw('Image', {
                Size = newUDim2(1,0,1,0);
                Data = self.images.gradientp90;
                Parent = notification.background;
                Transparency = .5;
                ZIndex = z+1;
            })

            notification.accentBar = utility:Draw('Square',{
                Size = newUDim2(0,5,1,4);
                Position = newUDim2(0,0,0,-2);
                Parent = notification.background;
                ThemeColor = color == nil and 'Accent' or '';
                ZIndex = z+5;
            })

            notification.text = utility:Draw('Text', {
                Position = newUDim2(0,13,0,2);
                ThemeColor = 'Primary Text';
                Text = message;
                Outline = true;
                Font = 2;
                Size = 13;
                ZIndex = z+4;
                Parent = notification.background;
            })

            if color then
                notification.accentBar.Color = color;
            end

        end

        function notification:Remove()
            library.notifications[notification] = nil;
            self.holder:Remove();
            library:UpdateNotifications()
        end

        task.spawn(function()
            self:UpdateNotifications();
            notification.background.Size = newUDim2(0, notification.text.TextBounds.X + 20, 0, 19)
            task.wait();
            utility:Tween(notification.background, 'Position', newUDim2(0,0,0, 0), .1);
            task.wait(time);
            for i,v in next, notification do
                if typeof(v) ~= 'function' then
                    utility:Tween(v, 'Transparency', 0, .15);
                end
            end
            utility:Connection(utility:Tween(notification.background, 'Position', newUDim2(0,-500,0, 0), .25).Completed, (function()
                notification:Remove();
            end))
        end)

    end

    function self:UpdateNotifications()
        local i = 0
        for v in next, self.notifications do
            utility:Tween(v.holder, 'Position', newUDim2(0,0,0, 75 + (i * 30)), .15)
            i += 1
        end
    end

    function self.NewIndicator(data)
        local indicator = {
            title = data.title or 'indicator',
            enabled = data.enabled or false,
            position = data.position or newUDim2(0,15,0,300),
            values = {},
            objects = {valueObjects = {}},
            spacing = '   ',
        };

        table.insert(self.indicators, indicator)

        -- Create Objects --
        do
            local z = self.zindexOrder.indicator;
            local objs = indicator.objects;

            objs.background = utility:Draw('Square', {
                Size = newUDim2(0, 200, 0, 16);
                Position = indicator.position;
                ThemeColor = 'Background';
                ZIndex = z;
            })

            objs.border1 = utility:Draw('Square', {
                Size = newUDim2(1,2,1,2);
                Position = newUDim2(0,-1,0,-1);
                ThemeColor = 'Border 2';
                Parent = objs.background;
                ZIndex = z-1;
            })

            objs.border2 = utility:Draw('Square', {
                Size = newUDim2(1,2,1,2);
                Position = newUDim2(0,-1,0,-1);
                ThemeColor = 'Border 3';
                Parent = objs.border1;
                ZIndex = z-2;
            })

            objs.topborder = utility:Draw('Square', {
                Size = newUDim2(1,0,0,1);
                ThemeColor = 'Accent';
                Parent = objs.background;
                ZIndex = z+1;
            })

            objs.textlabel = utility:Draw('Text', {
                Position = newUDim2(.5,0,0,1);
                ThemeColor = 'Primary Text';
                Text = indicator.title;
                Size = 13;
                Font = 2;
                ZIndex = z+2;
                Center = true;
                Outline = true;
                Parent = objs.background;
            });

        end
        --------------------

        function indicator:Update()
            local xSize  = 125
            local yPos  = 0
            table.sort(self.values, function(a,b)
                return a.order < b.order;
            end)

            for _,v in next, self.values do
                v.objects.keyLabel.Text = tostring(v.key);
                v.objects.valueLabel.Text = tostring(v.value);
            
                v.objects.valueLabel.Position = newUDim2(1,-(v.objects.valueLabel.TextBounds.X + 3),0,0)
                v.objects.background.Position = newUDim2(0,0,1,3 + yPos)
                v.objects.background.Visible = v.enabled

                if v.enabled then
                    yPos = yPos + 16 + 3
                    local x = (v.objects.keyLabel.TextBounds.X + 10 + v.objects.valueLabel.TextBounds.X)
                    if x > xSize then
                        xSize = x
                    end
                end
            end

            self.objects.background.Size = newUDim2(0,xSize + 8,0,16)
            self.objects.background.Position = self.position
        end

        function indicator:AddValue(data)
            local value = {
                key = data.key or '',
                value = data.value or '',
                order = data.order or #self.values+1,
                enabled = data.enabled == nil and true or data.enabled,
                objects = {},
            }

            table.insert(self.values, value);

            -- Create Objects --
            do
                local z = library.zindexOrder.indicator;
                local objs = value.objects;

                objs.background = utility:Draw('Square', {
                    Size = newUDim2(1, 0, 0, 16);
                    ThemeColor = 'Background';
                    ZIndex = z;
                    Parent = indicator.objects.background;
                })
    
                objs.border1 = utility:Draw('Square', {
                    Size = newUDim2(1,2,1,2);
                    Position = newUDim2(0,-1,0,-1);
                    ThemeColor = 'Border 2';
                    Parent = objs.background;
                    ZIndex = z-1;
                })
    
                objs.border2 = utility:Draw('Square', {
                    Size = newUDim2(1,2,1,2);
                    Position = newUDim2(0,-1,0,-1);
                    ThemeColor = 'Border 3';
                    Parent = objs.border1;
                    ZIndex = z-2;
                })
    
                objs.keyLabel = utility:Draw('Text', {
                    Position = newUDim2(0,3,0,1);
                    ThemeColor = 'Option Text 2';
                    Size = 13;
                    Font = 2;
                    ZIndex = z+2;
                    Outline = true;
                    Parent = objs.background;
                });

                objs.valueLabel = utility:Draw('Text', {
                    Position = newUDim2(0,0,0,1);
                    ThemeColor = 'Option Text 2';
                    Size = 13;
                    Font = 2;
                    ZIndex = z+2;
                    Outline = true;
                    Parent = objs.background;
                });

            end
            --------------------

            function value:Remove()
                table.remove(indicator.values, table.find(indicator.values, value))
                self.objects.background:Remove()
                table.clear(self)
                indicator:Update();
            end

            function value:SetEnabled(bool)
                if typeof(bool) == 'boolean' then
                    self.enabled = bool
                    indicator:Update()
                end
            end

            function value:SetValue(str)
                if typeof(str) == 'string' then
                    self.value = str
                    indicator:Update()
                end
            end

            function value:SetKey(str)
                if typeof(str) == 'string' then
                    self.key = str
                    indicator:Update()
                end
            end

            self:Update()
            return value
        end

        function indicator:GetValue(idx)
            if typeof(idx) == 'number' then
                return self.values[idx]
            else
                for i,v in next, self.values do
                    if v.key == idx then
                        return v
                    end
                end
            end
        end

        function indicator:SetEnabled(bool)
            if typeof(bool) == 'boolean' then
                self.enabled = bool;
                self.objects.background.Visible = bool;
                self:Update();
            end
        end

        function indicator:SetPosition(udim2)
            if typeof(udim2) == 'UDim2' then
                self.position = udim2
                self.objects.background.Position = udim2;
            end
        end

        for i,v in next, data.values or {} do
            indicator:AddValue({key = tostring(i), value = tostring(v)})
        end

        indicator:SetEnabled(indicator.enabled);
        return indicator
    end

    -- Build rounded 18px capsules from horizontal strips instead of end dots.
    local function roundedSliderBar(parent, color, z)
        local radius = 9
        for y = 0, 16, 2 do
            local dy = (y + 1) - radius
            local inset = math.ceil(radius - math.sqrt(math.max(0, radius * radius - dy * dy)))
            utility:Draw('Square', {
                Size = newUDim2(1, 0, 0, 2);
                Position = newUDim2(0, 0, 0, y);
                RoundInset = inset;
                ThemeColor = color; ZIndex = z; Parent = parent;
            })
        end
    end

    function self.NewWindow(data)
        local window = {
            title = data.title or '',
            selectedTab = nil;
            tabs = {},
            objects = {},
            colorpicker = {
                objects = {};
                color = c3new(1,0,0);
                trans = 0;
            };
            dropdown = {
                objects = {
                    values = {};
                };
                max = 5;
            }
        };

        table.insert(library.windows, window);

        ----- Create Objects ----
        do
            local size = data.size or newUDim2(0, 525, 0, 650);
            local position = data.position or newUDim2(0, 250, 0, 150);
            local objs = window.objects;
            local z = library.zindexOrder.window;

            objs.background = utility:Draw('Square', {
                Size = size;
                Position = position;
                ThemeColor = 'Background';
                ZIndex = z;
            })

            objs.innerBorder1 = utility:Draw('Square', {
                Size = newUDim2(1,2,1,2);
                Position = newUDim2(0,-1,0,-1);
                ThemeColor = 'Border 3';
                ZIndex = z-1;
                Parent = objs.background;
            })

            objs.innerBorder2 = utility:Draw('Square', {
                Size = newUDim2(1,2,1,2);
                Position = newUDim2(0,-1,0,-1);
                ThemeColor = 'Border 1';
                ZIndex = z-2;
                Parent = objs.innerBorder1;
            })

            objs.midBorder = utility:Draw('Square', {
                Size = newUDim2(1,10,1,25);
                Position = newUDim2(0,-5,0,-20);
                ThemeColor = 'Border 2';
                ZIndex = z-3;
                Parent = objs.innerBorder2;
            })

            objs.outerBorder1 = utility:Draw('Square', {
                Size = newUDim2(1,2,1,2);
                Position = newUDim2(0,-1,0,-1);
                ThemeColor = 'Border 1';
                ZIndex = z-4;
                Parent = objs.midBorder;
            })

            objs.outerBorder2 = utility:Draw('Square', {
                Size = newUDim2(1,2,1,2);
                Position = newUDim2(0,-1,0,-1);
                ThemeColor = 'Border 3';
                ZIndex = z-5;
                Parent = objs.outerBorder1;
            })

            objs.topBorder = utility:Draw('Square', {
                Size = newUDim2(1,0,0,1);
                ThemeColor = 'Accent';
                ZIndex = z+1;
                Parent = objs.background;
            })

            objs.title = utility:Draw('Text', {
                Position = newUDim2(0,7,0,2);
                ThemeColor = 'Primary Text';
                Text = window.title;
                Font = 2;
                Size = 15;
                ZIndex = z+1;
                Outline = true;
                Parent = objs.midBorder;
            })

            objs.groupBackground = utility:Draw('Square', {
                Size = newUDim2(1,-114,1,-16);
                Position = newUDim2(0,106,0,8);
                ThemeColor = 'Group Background';
                ZIndex = z+5;
                Parent = objs.background;
            })

            objs.groupInnerBorder = utility:Draw('Square', {
                Size = newUDim2(1,2,1,2);
                Position = newUDim2(0,-1,0,-1);
                ThemeColor = 'Border 1';
                ZIndex = z+4;
                Parent = objs.groupBackground;
            })

            objs.groupOuterBorder = utility:Draw('Square', {
                Size = newUDim2(1,2,1,2);
                Position = newUDim2(0,-1,0,-1);
                ThemeColor = 'Border 3';
                ZIndex = z+3;
                Parent = objs.groupInnerBorder;
            })

            objs.sidebar = utility:Draw('Square', {
                Size = newUDim2(0, 94, 1, -16); Position = newUDim2(0, 5, 0, 8);
                ThemeColor = 'Background'; ZIndex = z+3; Parent = objs.background;
            })
            objs.brand = utility:Draw('Text', {
                Text = 'Dada'; Size = 21; Font = 2; Outline = false;
                ThemeColor = 'Accent'; Position = newUDim2(0, 12, 0, 8);
                ZIndex = z+7; Parent = objs.sidebar;
            })
            objs.brandCaption = utility:Draw('Text', {
                Text = 'PRISON LIFE'; Size = 15; Font = 2; Outline = false;
                ThemeColor = 'Option Text 3'; Position = newUDim2(0, 12, 0, 33);
                ZIndex = z+7; Parent = objs.sidebar;
            })
            objs.sidebarDivider = utility:Draw('Square', {
                Size = newUDim2(1, -20, 0, 1); Position = newUDim2(0, 10, 0, 55);
                ThemeColor = 'Border 1'; ZIndex = z+7; Parent = objs.sidebar;
            })
            objs.tabHolder = utility:Draw('Square', {
                Size = newUDim2(1,-12,1,-66);
                Position = newUDim2(0,6,0,64);
                Parent = objs.sidebar;
                Transparency = 0;
                ZIndex = z+4;
            })

            objs.columnholder1 = utility:Draw('Square', {
                Size = newUDim2(.5, -14, 1, -24);
                Position = newUDim2(0, 8, 0, 12);
                Transparency = 0;
                ZIndex = z+6;
                Parent = objs.groupBackground;
            })

            objs.columnholder2 = utility:Draw('Square', {
                Size = newUDim2(.5, -14, 1, -24);
                Position = newUDim2(.5, 6, 0, 12);
                Transparency = 0;
                ZIndex = z+6;
                Parent = objs.groupBackground;
            })


            objs.dragdetector = utility:Draw('Square',{
                Size = newUDim2(1,0,1,0);
                Parent = objs.midBorder;
                Transparency = 0;
                ZIndex = z+2;
            })

            local dragging, mouseStart, objStart;

            utility:Connection(objs.dragdetector.MouseButton1Down, function(pos)
                dragging = true;
                mouseStart = newUDim2(0, pos.X, 0, pos.Y);
                objStart = objs.background.Position;
            end)

            utility:Connection(button1up, function()
                dragging = false;
            end)

            utility:Connection(mousemove, function(pos)
                if dragging then
                    if window.open then
                        objs.background.Position = objStart + newUDim2(0, pos.X, 0, pos.Y) - mouseStart;
                    else
                        dragging = false
                    end
                end
            end)

        end
        -------------------------

        -- No track, arrows or thumb. Wheel easing; direct touch swipe above.
        do
            utility:Connection(inputservice.InputChanged, function(input)
                if library.open and window.open and input.UserInputType == Enum.UserInputType.MouseWheel
                    and utility:MouseOver(window.objects.groupBackground.Object) and window.selectedTab then
                    local hovered = utility:GetHoverObject()
                    if hovered and hovered.ZIndex >= library.zindexOrder.window + 60 then return end
                    local tab = window.selectedTab
                    tab.scrollTarget = math.clamp((tab.scrollTarget or tab.scrollOffset)
                        - input.Position.Z * 54, 0, tab.maxScroll)
                end
            end)
            utility:Connection(runservice.RenderStepped, function(dt)
                local tab = window.selectedTab
                if not library.open or not window.open or not tab or not tab.scrollTarget then return end
                local target = math.clamp(tab.scrollTarget, 0, tab.maxScroll)
                local delta = target - tab.scrollOffset
                if math.abs(delta) < .25 then
                    tab:Scroll(delta)
                    tab.scrollTarget = nil
                else
                    tab:Scroll(delta * (1 - math.exp(-18 * dt)))
                end
            end)
        end

        -- Create Color Picker --
        do
            -- Objects
            do
                local objs = window.colorpicker.objects;
                local z = library.zindexOrder.colorpicker;

                objs.background = utility:Draw('Square', {
                    Visible = false;
                    Size = newUDim2(0,200,0,242);
                    Position = newUDim2(1,-205,0, math.max(2, math.min(25, window.objects.background.Object.Size.Y - 244)));
                    ThemeColor = 'Background';
                    ZIndex = z;
                    Parent = window.objects.background;
                })

                objs.border1 = utility:Draw('Square', {
                    Size = newUDim2(1,2,1,2);
                    Position = newUDim2(0,-1,0,-1);
                    ThemeColor = 'Border';
                    ZIndex = z-1;
                    Parent = objs.background;
                })

                objs.border2 = utility:Draw('Square', {
                    Size = newUDim2(1,2,1,2);
                    Position = newUDim2(0,-1,0,-1);
                    ThemeColor = 'Border 1';
                    ZIndex = z-2;
                    Parent = objs.border1;
                })

                objs.border3 = utility:Draw('Square', {
                    Size = newUDim2(1,2,1,2);
                    Position = newUDim2(0,-1,0,-1);
                    ThemeColor = 'Border';
                    ZIndex = z-3;
                    Parent = objs.border2;
                })

                objs.statusText = utility:Draw('Text', {
                    Position = newUDim2(0,5,0,4);
                    Text = 'colorpicker_status_text';
                    ThemeColor = 'Option Text 1';
                    Size = 15;
                    Font = 2;
                    Outline = true;
                    ZIndex = z+1;
                    Parent = objs.background;
                })

                objs.closePicker = utility:Draw('Square', {
                    Size = newUDim2(0, 22, 0, 20);
                    Position = newUDim2(1, -23, 0, 1);
                    ThemeColor = 'Option Background';
                    ZIndex = z+10;
                    Parent = objs.background;
                })
                objs.closePickerText = utility:Draw('Text', {
                    Position = newUDim2(.5, 0, 0, 2);
                    Text = 'X';
                    ThemeColor = 'Option Text 1';
                    Size = 15;
                    Font = 2;
                    Center = true;
                    Outline = true;
                    ZIndex = z+11;
                    Parent = objs.closePicker;
                })
                utility:Connection(objs.closePicker.MouseButton1Down, function()
                    local selected = window.colorpicker.selected
                    if selected then selected:SetOpen(false) end
                end)

                objs.mainColor = utility:Draw('Square', {
                    Size = newUDim2(0, 175, 0, 175);
                    Position = newUDim2(0, 5, 0, 25);
                    Color = c3new(1,0,0);
                    ZIndex = z+2;
                    Parent = objs.background;
                })

                objs.sat1 = utility:Draw('Image', {
                    Size = newUDim2(1,0,1,0);
                    Data = "\137\080\078\071\013\010\026\010\000\000\000\013\073\072\068\082\000\000\001\164\000\000\001\164\008\004\000\000\000\212\069\153\190\000\000\000\004\103\065\077\065\000\000\177\143\011\252\097\005\000\000\000\032\099\072\082\077\000\000\122\037\000\000\128\131\000\000\249\255\000\000\128\233\000\000\117\048\000\000\234\096\000\000\058\152\000\000\023\111\146\095\197\070\000\000\000\002\098\075\071\068\000\255\135\143\204\191\000\000\000\009\112\072\089\115\000\000\011\019\000\000\011\019\001\000\154\156\024\000\000\000\007\116\073\077\069\007\229\007\012\018\047\050\183\194\093\202\000\000\003\172\073\068\065\084\120\218\237\211\057\018\194\048\016\069\193\063\186\255\157\033\050\165\210\102\010\039\004\221\001\088\032\198\096\252\042\121\037\149\100\245\152\084\119\116\061\206\071\243\171\253\106\183\174\225\044\253\187\181\217\093\063\239\190\214\109\187\167\109\038\214\048\231\110\098\027\038\180\229\167\231\089\109\123\150\211\196\241\252\223\077\156\191\201\253\239\152\039\172\231\220\095\209\039\255\227\105\119\150\123\198\059\044\135\251\047\219\163\245\250\243\220\002\060\038\036\016\018\008\009\132\004\008\009\132\004\066\002\033\001\066\002\033\129\144\064\072\128\144\064\072\032\036\016\018\032\036\016\018\008\009\132\004\008\009\132\004\066\002\033\001\066\002\033\129\144\000\033\129\144\064\072\032\036\064\072\032\036\016\018\008\009\016\018\008\009\132\004\066\002\132\004\066\002\033\129\144\000\033\129\144\064\072\032\036\064\072\032\036\016\018\008\009\016\018\008\009\132\004\008\009\132\004\066\002\033\001\066\002\033\129\144\064\072\128\144\064\072\032\036\016\018\032\036\016\018\008\009\132\004\008\009\132\004\066\002\033\001\066\002\033\129\144\064\072\046\001\008\009\132\004\066\002\132\004\066\002\033\129\144\000\033\129\144\064\072\032\036\064\072\032\036\016\018\008\009\016\018\008\009\132\004\066\002\132\004\066\002\033\129\144\000\033\129\144\064\072\128\144\064\072\032\036\016\018\032\036\016\018\008\009\132\004\008\009\132\004\066\002\033\001\066\002\033\129\144\064\072\128\144\064\072\032\036\016\018\032\036\016\018\008\009\132\004\008\009\132\004\066\002\132\004\066\002\033\129\144\000\033\129\144\064\072\032\036\064\072\032\036\016\018\008\009\016\018\008\009\132\004\066\002\132\004\066\002\033\129\144\000\033\129\144\064\072\032\036\064\072\032\036\016\018\032\036\016\018\008\009\132\004\008\009\132\004\066\002\033\001\066\002\033\129\144\064\072\128\144\064\072\032\036\016\018\032\036\016\018\008\009\132\004\008\009\132\004\066\002\132\004\066\002\033\129\144\000\033\129\144\064\072\032\036\064\072\032\036\016\018\008\009\016\018\008\009\132\004\066\002\132\004\066\002\033\129\144\000\033\129\144\064\072\032\036\064\072\032\036\016\018\032\036\016\018\008\009\132\004\008\009\132\004\066\002\033\001\066\002\033\129\144\064\072\128\144\064\072\032\036\016\018\032\036\016\018\008\009\132\004\008\009\132\004\066\002\033\001\066\002\033\129\144\000\033\129\144\064\072\032\036\064\072\032\036\016\018\008\009\016\018\008\009\132\004\066\002\132\004\066\002\033\129\144\000\033\129\144\064\072\032\036\064\072\032\036\016\018\032\036\016\018\008\009\132\004\008\009\132\004\066\002\033\001\066\002\033\129\144\064\072\128\144\064\072\032\036\016\018\032\036\016\018\008\009\132\004\008\009\132\004\066\002\033\001\066\002\033\129\144\000\033\129\144\064\072\032\036\064\072\032\036\016\018\008\009\016\018\008\009\132\004\066\002\132\004\066\002\033\129\144\000\033\129\144\064\072\032\036\064\072\032\036\016\018\008\009\016\018\008\009\132\004\008\009\132\004\066\002\033\001\066\002\033\129\144\064\072\128\144\064\072\032\036\016\018\032\036\016\018\008\009\132\004\008\009\132\004\066\002\033\001\066\002\033\129\144\064\072\046\001\008\009\132\004\066\002\132\004\066\002\033\129\144\000\033\129\144\064\072\032\036\064\072\032\036\016\018\008\009\016\018\008\009\132\004\066\002\132\004\066\002\033\129\144\000\033\129\144\064\072\128\144\064\072\032\036\016\018\032\036\016\018\008\009\132\004\008\009\132\004\066\002\033\001\066\002\033\129\144\064\072\128\144\064\072\032\036\016\018\032\036\016\018\008\009\132\004\008\009\132\004\066\002\132\004\066\002\033\129\144\000\033\129\144\064\072\032\036\064\072\032\036\016\018\008\009\016\018\008\009\132\004\066\002\132\004\066\002\033\129\144\000\033\129\144\064\072\032\036\064\072\032\036\016\018\032\036\016\018\252\151\055\237\244\005\069\023\051\126\203\000\000\000\037\116\069\088\116\100\097\116\101\058\099\114\101\097\116\101\000\050\048\050\049\045\048\055\045\049\050\084\049\056\058\052\055\058\053\048\043\048\048\058\048\048\140\101\051\221\000\000\000\037\116\069\088\116\100\097\116\101\058\109\111\100\105\102\121\000\050\048\050\049\045\048\055\045\049\050\084\049\056\058\052\055\058\053\048\043\048\048\058\048\048\253\056\139\097\000\000\000\000\073\069\078\068\174\066\096\130";
                    ZIndex = z+3;
                    Parent = objs.mainColor;
                })

                objs.sat2 = utility:Draw('Image', {
                    Size = newUDim2(1,0,1,0);
                    Data = "\137\080\078\071\013\010\026\010\000\000\000\013\073\072\068\082\000\000\001\164\000\000\001\164\008\004\000\000\000\212\069\153\190\000\000\000\004\103\065\077\065\000\000\177\143\011\252\097\005\000\000\000\032\099\072\082\077\000\000\122\037\000\000\128\131\000\000\249\255\000\000\128\233\000\000\117\048\000\000\234\096\000\000\058\152\000\000\023\111\146\095\197\070\000\000\000\002\098\075\071\068\000\255\135\143\204\191\000\000\000\009\112\072\089\115\000\000\011\019\000\000\011\019\001\000\154\156\024\000\000\000\007\116\073\077\069\007\229\007\012\018\047\032\068\123\044\130\000\000\003\226\073\068\065\084\120\218\237\216\193\009\192\064\008\069\065\055\164\255\154\115\245\224\109\017\140\204\148\016\248\060\055\017\000\048\193\137\227\035\192\173\199\039\000\067\130\017\094\167\029\040\018\024\018\056\237\000\069\002\067\002\167\029\040\018\096\072\096\072\224\141\004\134\004\056\237\192\144\192\144\192\027\009\080\036\048\036\112\218\129\034\001\138\004\138\004\134\004\078\059\064\145\064\145\064\145\000\067\002\167\029\024\018\056\237\000\069\002\069\002\067\002\167\029\160\072\160\072\160\072\160\072\128\034\129\033\129\211\014\020\009\080\036\048\036\112\218\129\034\001\138\004\134\004\078\059\080\036\064\145\192\144\192\105\007\040\018\040\018\040\018\024\018\224\180\003\067\002\067\002\111\036\192\144\192\105\007\138\004\138\004\040\018\024\018\056\237\064\145\000\067\002\167\029\040\018\040\018\160\072\096\072\224\180\003\069\082\036\080\036\080\036\048\036\192\105\007\138\004\138\004\138\004\024\018\056\237\064\145\064\145\000\069\002\067\002\167\029\040\018\096\072\224\180\003\069\002\069\002\020\009\012\009\156\118\160\072\128\034\129\034\129\033\001\078\059\080\036\080\036\080\036\192\144\192\105\007\138\004\134\004\056\237\064\145\064\145\096\123\145\076\009\156\118\224\180\003\069\002\020\009\020\009\012\009\156\118\128\034\129\034\129\034\129\033\001\078\059\104\047\146\041\129\034\129\055\018\024\018\224\180\003\069\002\067\002\167\029\160\072\160\072\160\072\096\072\128\033\129\033\193\124\126\054\128\034\129\033\129\211\014\080\036\048\036\048\036\048\036\160\226\103\003\040\018\024\018\056\237\000\069\002\069\130\121\069\050\037\112\218\129\211\014\020\009\080\036\080\036\048\036\112\218\001\085\145\076\009\020\009\188\145\192\144\000\167\029\040\018\040\018\040\018\080\013\073\147\192\105\007\078\059\048\036\192\105\007\138\004\134\004\134\004\024\018\180\240\179\001\020\009\020\009\020\009\048\036\048\036\048\036\088\200\207\006\080\036\048\036\112\218\001\185\072\166\004\138\004\222\072\096\072\128\211\014\020\009\012\009\012\009\048\036\104\225\103\003\040\018\024\018\056\237\128\092\036\083\002\069\002\111\036\048\036\192\105\007\138\004\138\004\138\004\084\067\210\036\112\218\129\211\014\012\009\112\218\129\034\129\034\193\194\034\153\018\056\237\192\105\007\138\004\040\018\040\018\024\018\024\018\096\072\208\194\207\006\080\036\048\036\112\218\001\185\072\166\004\138\004\222\072\096\072\128\211\014\020\009\012\009\012\009\048\036\104\225\103\003\040\018\024\018\056\237\000\069\002\067\002\067\002\067\002\042\126\054\128\034\129\034\129\034\001\134\004\078\059\152\087\036\083\002\167\029\056\237\064\145\000\069\002\069\002\067\002\167\029\080\021\201\148\064\145\192\027\009\012\009\112\218\129\034\129\034\129\034\001\134\004\134\004\134\004\139\249\217\000\138\004\134\004\078\059\064\145\192\144\192\105\007\138\004\024\018\024\018\024\018\172\230\103\003\040\018\040\018\040\018\096\072\224\180\003\069\002\069\002\020\009\012\009\156\118\176\188\072\166\004\138\004\222\072\096\072\128\211\014\020\009\012\009\156\118\128\034\129\034\129\034\129\033\001\078\059\080\036\080\036\080\036\192\144\192\105\007\138\004\138\004\040\018\024\018\056\237\064\145\000\067\002\167\029\040\018\160\072\160\072\096\072\224\180\003\020\009\020\009\020\009\012\009\112\218\129\034\129\034\129\034\001\134\004\078\059\080\036\080\036\064\145\192\144\192\105\007\138\004\024\018\056\237\064\145\064\145\000\069\002\067\002\167\029\160\072\160\072\096\072\224\180\003\020\009\020\009\020\009\020\009\048\036\112\218\129\034\129\033\001\078\059\048\036\048\036\240\070\002\012\009\156\118\160\072\160\072\128\034\129\034\129\033\129\211\206\071\000\069\002\069\002\067\002\156\118\096\072\096\072\224\141\004\024\018\056\237\064\145\064\145\000\067\002\167\029\040\018\040\018\160\072\096\072\224\180\003\069\002\020\009\020\009\012\009\156\118\128\034\129\033\129\211\014\080\036\080\036\080\036\048\036\192\105\007\138\004\134\004\078\059\064\145\192\144\192\144\192\027\009\080\036\048\036\248\131\015\235\121\006\034\128\077\057\124\000\000\000\037\116\069\088\116\100\097\116\101\058\099\114\101\097\116\101\000\050\048\050\049\045\048\055\045\049\050\084\049\056\058\052\055\058\051\050\043\048\048\058\048\048\221\149\043\115\000\000\000\037\116\069\088\116\100\097\116\101\058\109\111\100\105\102\121\000\050\048\050\049\045\048\055\045\049\050\084\049\056\058\052\055\058\051\050\043\048\048\058\048\048\172\200\147\207\000\000\000\000\073\069\078\068\174\066\096\130";
                    ZIndex = z+4;
                    Parent = objs.mainColor;
                })

                objs.colorBorder = utility:Draw('Square', {
                    Size = newUDim2(1,2,1,2);
                    Position = newUDim2(0,-1,0,-1);
                    ThemeColor = 'Border';
                    ZIndex = z+1;
                    Parent = objs.mainColor;
                })

                objs.mainDetector = utility:Draw('Square',{
                    Size = newUDim2(1,0,1,0);
                    Transparency = 0;
                    ZIndex = z+10;
                    Parent = objs.mainColor;
                })

                objs.hue = utility:Draw('Image', {
                    Size = newUDim2(0,175,0,10);
                    Position = newUDim2(0,5,0,205);
                    Data = library.images.colorhue;
                    ZIndex = z+2;
                    Parent = objs.background;
                })

                objs.hueBorder = utility:Draw('Square', {
                    Size = newUDim2(1,2,1,2);
                    Position = newUDim2(0,-1,0,-1);
                    ThemeColor = 'Border';
                    ZIndex = z+1;
                    Parent = objs.hue;
                })

                objs.hueDetector = utility:Draw('Square',{
                    Size = newUDim2(1,0,1,0);
                    Transparency = 0;
                    ZIndex = z+10;
                    Parent = objs.hue;
                })

                objs.transColor = utility:Draw('Square', {
                    Size = newUDim2(0,10,0,175);
                    Position = newUDim2(0,185,0,25);
                    Color = c3new(1,0,0);
                    ZIndex = z+2;
                    Parent = objs.background;
                })

                objs.trans = utility:Draw('Image', {
                    Size = newUDim2(1,0,1,0);
                    Data = library.images.colortrans;
                    ZIndex = z+3;
                    Parent = objs.transColor;
                })

                objs.transBorder = utility:Draw('Square', {
                    Size = newUDim2(1,2,1,2);
                    Position = newUDim2(0,-1,0,-1);
                    ThemeColor = 'Border';
                    ZIndex = z+1;
                    Parent = objs.transColor;
                })

                objs.transDetector = utility:Draw('Square',{
                    Size = newUDim2(1,0,1,0);
                    Transparency = 0;
                    ZIndex = z+10;
                    Parent = objs.transColor;
                })

                objs.pointer = utility:Draw('Square', {
                    Size = newUDim2(0,2,0,2);
                    Position = newUDim2(0,0,0,0);
                    Color = c3new(1,1,1);
                    ZIndex = z+6;
                    Parent = objs.mainColor;
                })

                objs.pointerBorder = utility:Draw('Square', {
                    Size = newUDim2(1,2,1,2);
                    Position = newUDim2(0,-1,0,-1);
                    Color = c3new(0,0,0);
                    ZIndex = z+5;
                    Parent = objs.pointer;
                })

                objs.hueSlider = utility:Draw('Square', {
                    Size = newUDim2(0,1,1,0);
                    Color = c3new(1,1,1);
                    ZIndex = z+4;
                    Parent = objs.hue;
                })

                objs.hueSliderBorder = utility:Draw('Square', {
                    Size = newUDim2(1,2,1,2);
                    Position = newUDim2(0,-1,0,-1);
                    Color = c3new(0,0,0);
                    ZIndex = z+3;
                    Parent = objs.hueSlider;
                })

                objs.transSlider = utility:Draw('Square', {
                    Size = newUDim2(1,0,0,1);
                    Color = c3new(1,1,1);
                    ZIndex = z+5;
                    Parent = objs.trans;
                })

                objs.transSliderBorder = utility:Draw('Square', {
                    Size = newUDim2(1,2,1,2);
                    Position = newUDim2(0,-1,0,-1);
                    Color = c3new(0,0,0);
                    ZIndex = z+4;
                    Parent = objs.transSlider;
                })

                objs.rBackground = utility:Draw('Square', {
                    Size = newUDim2(0, 60, 0, 15);
                    Position = newUDim2(0, 5, 1, - 20);
                    ThemeColor = 'Option Background';
                    Parent = objs.background;
                    ZIndex = z+5;
                })

                objs.rBorder = utility:Draw('Square', {
                    Size = newUDim2(1,2,1,2);
                    Position = newUDim2(0,-1,0,-1);
                    Color = c3new(0,0,0);
                    ZIndex = z+4;
                    Parent = objs.rBackground;
                })

                objs.rText = utility:Draw('Text', {
                    Position = newUDim2(.5,0,0,0);
                    Color = c3new(1,.1,.1);
                    Text = 'R';
                    Size = 15;
                    Font = 2;
                    Outline = true;
                    Center = true;
                    ZIndex = z+6;
                    Parent = objs.rBackground;
                })

                objs.gBackground = utility:Draw('Square', {
                    Size = newUDim2(0, 60, 0, 15);
                    Position = newUDim2(0, 70, 1, - 20);
                    ThemeColor = 'Option Background';
                    Parent = objs.background;
                    ZIndex = z+5;
                })

                objs.gBorder = utility:Draw('Square', {
                    Size = newUDim2(1,2,1,2);
                    Position = newUDim2(0,-1,0,-1);
                    Color = c3new(0,0,0);
                    ZIndex = z+4;
                    Parent = objs.gBackground;
                })

                objs.gText = utility:Draw('Text', {
                    Position = newUDim2(.5,0,0,0);
                    Color = c3new(.1,1,.1);
                    Text = 'G';
                    Size = 15;
                    Font = 2;
                    Outline = true;
                    Center = true;
                    ZIndex = z+6;
                    Parent = objs.gBackground;
                })

                objs.bBackground = utility:Draw('Square', {
                    Size = newUDim2(0, 60, 0, 15);
                    Position = newUDim2(0, 135, 1, - 20);
                    ThemeColor = 'Option Background';
                    Parent = objs.background;
                    ZIndex = z+5;
                })

                objs.bBorder = utility:Draw('Square', {
                    Size = newUDim2(1,2,1,2);
                    Position = newUDim2(0,-1,0,-1);
                    Color = c3new(0,0,0);
                    ZIndex = z+4;
                    Parent = objs.bBackground;
                })

                objs.bText = utility:Draw('Text', {
                    Position = newUDim2(.5,0,0,0);
                    Color = c3new(.1,.1,1);
                    Text = 'B';
                    Size = 15;
                    Font = 2;
                    Outline = true;
                    Center = true;
                    ZIndex = z+6;
                    Parent = objs.bBackground;
                })

                local draggingHue, draggingSat, draggingTrans = false, false, false;

                local function updateSatVal(pos)
                    if window.colorpicker.selected ~= nil then
                        local hue, sat, val = window.colorpicker.selected.color:ToHSV()
                        X = (objs.mainColor.Object.Position.X + objs.mainColor.Object.Size.X) - objs.mainColor.Object.Position.X
                        Y = (objs.mainColor.Object.Position.Y + objs.mainColor.Object.Size.Y) - objs.mainColor.Object.Position.Y
                        X = math.clamp((pos.X - objs.mainColor.Object.Position.X) / X, 0, 0.995)
                        Y = math.clamp((pos.Y - objs.mainColor.Object.Position.Y) / Y, 0, 0.995)
                        sat, val = 1 - X, 1 - Y;
                        window.colorpicker.selected:SetColor(fromhsv(hue,sat,val));
                        window.colorpicker:Visualize(fromhsv(hue, sat, val), window.colorpicker.selected.trans);
                    end
                end

                local function updateHue(pos)
                    if window.colorpicker.selected ~= nil then
                        local hue, sat, val = window.colorpicker.selected.color:ToHSV()
                        X = (objs.hue.Object.Position.X + objs.hue.Object.Size.X) - objs.hue.Object.Position.X
                        X = math.clamp((pos.X - objs.hue.Object.Position.X) / X, 0, 0.995)
                        hue = 1 - X
                        window.colorpicker.selected:SetColor(fromhsv(hue,sat,val));
                        window.colorpicker:Visualize(fromhsv(hue, sat, val), window.colorpicker.selected.trans);
                    end
                end

                local function updateTrans(pos)
                    if window.colorpicker.selected ~= nil then
                        Y = (objs.trans.Object.Position.Y + objs.trans.Object.Size.Y) - objs.trans.Object.Position.Y
                        Y = math.clamp((pos.Y - objs.transColor.Object.Position.Y) / Y, 0, 0.995)
                        window.colorpicker.selected:SetTrans(Y);
                        window.colorpicker:Visualize(window.colorpicker.selected.color, Y);
                    end
                end

                utility:Connection(objs.mainDetector.MouseButton1Down, function(pos)
                    draggingSat = true;
                    updateSatVal(pos)
                end)

                utility:Connection(objs.hueDetector.MouseButton1Down, function(pos)
                    draggingHue = true;
                    updateHue(pos)
                end)

                utility:Connection(objs.transDetector.MouseButton1Down, function(pos)
                    draggingTrans = true;
                    updateTrans(pos)
                end)

                utility:Connection(mousemove, function(pos)
                    if library.open then
                        if draggingSat then
                            updateSatVal(pos)
                        elseif draggingHue then
                            updateHue(pos)
                        elseif draggingTrans then
                            updateTrans(pos)
                        end
                    end
                end)

                utility:Connection(button1up, function()
                    draggingSat = false;
                    draggingHue = false;
                    draggingTrans = false;
                end)

            end

            function window.colorpicker:Visualize(c3, a)
                if typeof(c3) ~= 'Color3' then return end
                if typeof(a) ~= 'number' then return end
                local h,s,v = c3:ToHSV();
                h = h == 0 and 1 or h;
                self.color = c3;
                self.trans = a;
                self.objects.mainColor.Color = fromhsv(h,1,1);
                self.objects.transColor.Color = fromhsv(h,s,v);
                self.objects.hueSlider.Position = newUDim2(1 - h, 0,0,0);
                self.objects.transSlider.Position = newUDim2(0,0,a,0);
                self.objects.pointer.Position = newUDim2(1 - s, 0, 1 - v, 0);
                self.objects.statusText.Text = 'Editing : Unknown';
                if self.selected ~= nil then
                    local txt = 'Editing : Unknown';
                    if self.selected.text ~= nil and self.selected.text ~= '' then
                        txt = tostring(self.selected.text)
                    elseif self.selected.flag ~= nil and self.selected.flag ~= '' then
                        txt = tostring(self.selected.flag)
                    end
                    self.objects.statusText.Text = tostring(txt);
                end
            end
            
            window.colorpicker:Visualize(window.colorpicker.color, window.colorpicker.trans)

        end
        -------------------------

        ---- Create Dropdown ----
        do
            -- Default Objects
            do
                local objs = window.dropdown.objects;
                local z = library.zindexOrder.dropdown;

                objs.background = utility:Draw('Square', {
                    Visible = false;
                    Size = newUDim2(1,-3,0,50);
                    Position = newUDim2(0,3,1,0);
                    ThemeColor = 'Background';
                    ZIndex = z;
                    Parent = window.objects.background;
                })

                objs.border1 = utility:Draw('Square', {
                    Size = newUDim2(1,2,1,2);
                    Position = newUDim2(0,-1,0,-1);
                    ThemeColor = 'Border';
                    ZIndex = z-1;
                    Parent = objs.background;
                })

                objs.border2 = utility:Draw('Square', {
                    Size = newUDim2(1,2,1,2);
                    Position = newUDim2(0,-1,0,-1);
                    ThemeColor = 'Border 1';
                    ZIndex = z-2;
                    Parent = objs.border1;
                })

                objs.border3 = utility:Draw('Square', {
                    Size = newUDim2(1,2,1,2);
                    Position = newUDim2(0,-1,0,-1);
                    ThemeColor = 'Border';
                    ZIndex = z-3;
                    Parent = objs.border2;
                })

            end

            function window.dropdown:Refresh()
                if self.selected ~= nil then
                    local list = self.selected
                    for idx, value in next, list.values do
                        local valueObject = self.objects.values[idx]
                        if valueObject == nil then
                            valueObject = {};
                            valueObject.background = utility:Draw('Square', {
                                Size = newUDim2(1,-4,0,18);
                                Color = Color3.new(.25,.25,.25);
                                Transparency = 0;
                                ZIndex = library.zindexOrder.dropdown+1;
                                Parent = self.objects.background;
                            })
                            valueObject.text = utility:Draw('Text', {
                                Position = newUDim2(0,3,0,1);
                                ThemeColor = 'Option Text 2';
                                Text = tostring(value);
                                Size = 15;
                                Font = 2;
                                ZIndex = library.zindexOrder.dropdown+2;
                                Parent = valueObject.background;
                            })
                            valueObject.connection = utility:Connection(valueObject.background.MouseButton1Down, function()
                                local currentList = self.selected
                                if currentList then
                                    local val = currentList.values[idx]
                                    local currentSelected = currentList.selected;
                                    local newSelected = currentList.multi and {} or val;
                                    
                                    if currentList.multi then
                                        for i,v in next, currentSelected do
                                            if v == "none" then continue end
                                            newSelected[i] = v;
                                        end
                                        if table.find(newSelected, val) then
                                            table.remove(newSelected, table.find(newSelected, val));
                                        else
                                            table.insert(newSelected, val)
                                        end
                                    end

                                    currentList:Select(newSelected);
                                    if not currentList.multi then
                                        currentList.open = false;
                                        currentList.objects.openText.Text = '+';
                                        window.dropdown.selected = nil;
                                        window.dropdown.objects.background.Visible = false;
                                    end

                                    for idx, val in next, currentList.values do
                                        local valueObj = self.objects.values[idx]
                                        if valueObj then
                                            valueObj.background.Transparency = (typeof(newSelected) == 'table' and table.find(newSelected, val) or newSelected == val) and 1 or 0
                                        end
                                    end

                                end
                            end)
                            self.objects.values[idx] = valueObject
                        end
                    end

                    for idx, val in next, list.values do
                        local valueObj = self.objects.values[idx]
                        if valueObj then
                            valueObj.background.Transparency = (typeof(list.selected) == 'table' and table.find(list.selected, val) or list.selected == val) and 1 or 0
                        end
                    end

                    local y,padding = 2,2
                    for idx, obj in next, self.objects.values do
                        local valueStr = list.values[idx]
                        obj.background.Visible = valueStr ~= nil
                        if valueStr ~= nil then
                            obj.background.Position = newUDim2(0,2,0,y);
                            obj.text.Text = valueStr;
                            local entry = list.playerEntries and list.playerEntries[valueStr]
                            obj.text.ThemeColor = entry and '' or 'Option Text 2'
                            obj.text.Position = newUDim2(0, entry and 20 or 3, 0, 1)
                            if entry then obj.text.Color = entry.getColor() end
                            if entry and not obj.avatar then
                                local ok, avatar = pcall(function()
                                    return utility:Draw('Image', {
                                        Size = newUDim2(0, 14, 0, 14);
                                        Position = newUDim2(0, 2, 0, 2);
                                        Visible = false;
                                        ZIndex = library.zindexOrder.dropdown+3;
                                        Parent = obj.background;
                                    })
                                end)
                                if ok then obj.avatar = avatar end
                            end
                            if obj.avatar then
                                local available = entry and type(entry.avatarData) == 'string' and #entry.avatarData > 0
                                if available then pcall(function() obj.avatar.Data = entry.avatarData end) end
                                obj.avatar.Visible = available and true or false
                            end
                            y = y + obj.background.Object.Size.Y + padding;
                        end
                    end

                    self.objects.background.Size = newUDim2(1,-6,0,y);    

                end
            end
        
            window.dropdown:Refresh();
        end
        -------------------------

        local function tooltip(option)
            utility:Connection(option.objects.holder.MouseEnter, function()
                tooltipObjects.background.Visible = (not (option.tooltip == '' or option.tooltip == nil)) and true or false;
                tooltipObjects.riskytext.Visible = option.risky;
                tooltipObjects.text.Position = option.risky and newUDim2(0,60,0,0) or newUDim2(0,3,0,0)
                tooltipObjects.text.Text = tostring(option.tooltip);
                library.CurrentTooltip = option;
            end)
            utility:Connection(option.objects.holder.MouseLeave, function()
                if library.CurrentTooltip == option then
                    library.CurrentTooltip = nil;
                    tooltipObjects.background.Visible = false
                end
            end)
        end


        function window:SetOpen(bool)
            if typeof(bool) == 'boolean' then
                self.open = bool
                self.objects.background.Visible = bool
            end
        end

        function window:AddTab(text, order)
            local tab = {
                text = text;
                order = order or #self.tabs+1;
                callback = function() end;
                objects = {};
                sections = {};
                scrollOffset = 0;
                maxScroll = 0;
            }

            table.insert(self.tabs, tab);

            --- Create Objects ---
            do
                local objs = tab.objects;
                local z = library.zindexOrder.window + 5;

                objs.background = utility:Draw('Square', {
                    Size = newUDim2(0,50,1,0);
                    Parent = self.objects.tabHolder;
                    ThemeColor = 'Unselected Tab Background';
                    ZIndex = z;
                })

                objs.innerBorder = utility:Draw('Square', {
                    Size = newUDim2(1,2,1,2);
                    Position = newUDim2(0,-1,0,-1);
                    ThemeColor = 'Border 1';
                    ZIndex = z-1;
                    Parent = objs.background;
                })
    
                objs.outerBorder = utility:Draw('Square', {
                    Size = newUDim2(1,2,1,2);
                    Position = newUDim2(0,-1,0,-1);
                    ThemeColor = 'Border 3';
                    ZIndex = z-2;
                    Parent = objs.innerBorder;
                })

                objs.topBorder = utility:Draw('Square', {
                    Size = newUDim2(1,0,0,1);
                    ThemeColor = 'Unselected Tab Background';
                    ZIndex = z+1;
                    Parent = objs.background;
                })

                objs.text = utility:Draw('Text', {
                    ThemeColor = 'Unselected Tab Text';
                    Text = text;
                    Size = 15;
                    Font = 2;
                    ZIndex = z+1;
                    Outline = true;
                    Center = true;
                    Parent = objs.background;
                })

                utility:Connection(objs.background.MouseButton1Down, function()
                    tab:Select();
                end)

            end
            ----------------------

            function tab:AddSection(text, side, order)
                local section = {
                    text = tostring(text);
                    side = side == nil and 1 or clamp(side,1,2);
                    order = order or #self.sections+1;
                    enabled = true;
                    objects = {};
                    options = {};
                };

                table.insert(self.sections, section);

                --- Create Objects ---
                do
                    local objs = section.objects;
                    local z = library.zindexOrder.window+15;

                    objs.background = utility:Draw('Square', {
                        ThemeColor = 'Section Background';
                        ZIndex = z;
                        Parent = window.objects['columnholder'..(section.side)];
                        ClipContainer = window.objects['columnholder'..(section.side)];
                    })

                    objs.innerBorder = utility:Draw('Square', {
                        Size = newUDim2(1,2,1,1);
                        Position = newUDim2(0,-1,0,0);
                        ThemeColor = 'Border 3';
                        ZIndex = z-1;
                        Parent = objs.background;
                    })

                    objs.outerBorder = utility:Draw('Square', {
                        Size = newUDim2(1,2,1,1);
                        Position = newUDim2(0,-1,0,0);
                        ThemeColor = 'Border 1';
                        ZIndex = z-2;
                        Parent = objs.innerBorder;
                    })

                    objs.topBorder1 = utility:Draw('Square', {
                        Size = newUDim2(.025,1,0,1);
                        Position = newUDim2(0,-1,0,0);
                        ThemeColor = 'Accent';
                        ZIndex = z+1;
                        Parent = objs.background;
                    })

                    objs.topBorder2 = utility:Draw('Square', {
                        ThemeColor = 'Accent';
                        ZIndex = z+1;
                        Parent = objs.background;
                    })

                    objs.textlabel = utility:Draw('Text', {
                        Position = newUDim2(.0425,0,0,-7);
                        ThemeColor = 'Primary Text';
                        Size = 15;
                        Font = 2;
                        ZIndex = z+1;
                        Parent = objs.background;
                    })

                    objs.optionholder = utility:Draw('Square',{
                        Size = newUDim2(1-.03,0,1,-15);
                        Position = newUDim2(.015,0,0,13);
                        Transparency = 0;
                        ZIndex = z+1;
                        Parent = objs.background;
                    })
                    
                end
                ----------------------

                function section:SetText(text)
                    self.text = tostring(text);
                    self.objects.textlabel.Text = self.text;
                    local x = self.objects.background.AbsoluteSize.X - self.objects.textlabel.TextBounds.X - 13
                    self.objects.topBorder2.Size = newUDim2(0, x, 0, 1)
                    self.objects.topBorder2.Position = newUDim2(1, 1 + -x, 0, 0)
                end

                function section:UpdateOptions()
                    table.sort(self.options, function(a,b)
                        return a.order < b.order
                    end)

                    local ySize, padding = 15, 0;
                    for i,option in next, self.options do
                        option.objects.holder.Visible = option.enabled
                        if option.enabled then
                            option.objects.holder.Position = newUDim2(0,0,0,ySize-15);
                            ySize += option.objects.holder.AbsoluteSize.Y + padding;
                        end
                    end

                    self.objects.background.Size = newUDim2(1,0,0,ySize);

                end

                function section:SetEnabled(bool)
                    if typeof(bool) == 'boolean' then
                        section.enabled = bool;
                        tab:UpdateSections();
                    end
                end

                ------- Options -------

                -- // Toggle
                function section:AddToggle(data)
                    local toggle = {
                        class = 'toggle';
                        flag = data.flag;
                        text = '';
                        tooltip = '';
                        order = #self.options+1;
                        state = false;
                        risky = false;
                        callback = function() end;
                        enabled = true;
                        options = {};
                        objects = {};
                    };

                    local blacklist = {'objects'};
                    for i,v in next, data do
                        if not table.find(blacklist, i) then
                            toggle[i] = v
                        end
                    end

                    table.insert(self.options, toggle)

                    if toggle.flag then
                        library.flags[toggle.flag] = toggle.state;
                        library.options[toggle.flag] = toggle;
                    end

                    --- Create Objects ---
                    do
                        local objs = toggle.objects;
                        local z = library.zindexOrder.window+25;

                        objs.holder = utility:Draw('Square', {
                            Size = newUDim2(1,0,0,20);
                            Transparency = 0;
                            ZIndex = z+5;
                            Parent = section.objects.optionholder;
                        })

                        objs.background = utility:Draw('Square', {
                            Size = newUDim2(0,8,0,8);
                            Position = newUDim2(0,2,0,4);
                            ThemeColor = 'Option Background';
                            ZIndex = z+3;
                            Parent = objs.holder;
                        })

                        objs.gradient = utility:Draw('Image', {
                            Size = newUDim2(1,0,1,0);
                            Data = library.images.gradientp45;
                            Transparency = .25;
                            ZIndex = z+4;
                            Parent = objs.background;
                        })

                        objs.border1 = utility:Draw('Square', {
                            Size = newUDim2(1,2,1,2);
                            Position = newUDim2(0,-1,0,-1);
                            ThemeColor = 'Option Border 1';
                            ZIndex = z+2;
                            Parent = objs.background;
                        })

                        objs.border2 = utility:Draw('Square', {
                            Size = newUDim2(1,2,1,2);
                            Position = newUDim2(0,-1,0,-1);
                            ThemeColor = 'Option Border 2';
                            ZIndex = z+1;
                            Parent = objs.border1;
                        })

                        objs.text = utility:Draw('Text', {
                            Position = newUDim2(0,19,0,1);
                            ThemeColor = 'Option Text 3';
                            Size = 15;
                            Font = 2;
                            ZIndex = z+1;
                            Outline = true;
                            Parent = objs.holder;
                        })

                        utility:Connection(objs.holder.MouseEnter, function()
                            objs.border1.ThemeColor = 'Accent';
                        end)

                        utility:Connection(objs.holder.MouseLeave, function()
                            objs.border1.ThemeColor = toggle.state and 'Accent' or 'Option Border 1';
                        end)

                        utility:Connection(objs.holder.MouseButton1Down, function()
                            toggle:SetState(not toggle.state);
                        end)

                    end
                    ----------------------

                    function toggle:SetState(bool, nocallback)
                        if typeof(bool) == 'boolean' then
                            self.state = bool;
                            if self.flag then
                                library.flags[self.flag] = bool;
                            end

                            self.objects.border1.ThemeColor = bool and 'Accent' or (self.objects.holder.Hover and 'Accent' or 'Option Border 1');
                            self.objects.text.ThemeColor = bool and (self.risky and 'Risky Text Enabled' or 'Option Text 1') or (self.risky and 'Risky Text' or 'Option Text 3');
                            self.objects.background.ThemeColor = bool and 'Accent' or 'Option Background';
                            self.objects.background.ThemeColorOffset = bool and -55 or 0

                            if not nocallback then
                                self.callback(bool);
                            end

                        end
                    end

                    function toggle:SetText(str)
                        if typeof(str) == 'string' then
                            self.text = str;
                            self.objects.text.Text = str;
                        end
                    end

                    function toggle:UpdateOptions()
                        table.sort(self.options, function(a,b)
                            return a.order < b.order
                        end)

                        local x, y = 0, 0
                        for i,option in next, self.options do
                            option.objects.holder.Visible = option.enabled
                            if option.enabled then
                                if option.class == 'color' or option.class == 'bind' then
                                    option.objects.holder.Position = newUDim2(1,-option.objects.holder.Object.Size.X-x,0,0);
                                    x = x + option.objects.holder.Object.Size.X;
                                elseif option.class == 'slider' or option.class == 'list' then
                                    option.objects.holder.Position = newUDim2(0,0,1,-option.objects.holder.Object.Size.Y-y);
                                    y = y + option.objects.holder.Object.Size.Y;
                                end
                            end
                        end

                        self.objects.holder.Size = newUDim2(1,0,0,20 + y);
                        section:UpdateOptions()

                    end

                    -- // Toggle Addons
                    function toggle:AddColor(data)
                        local color = {
                            class = 'color';
                            flag = data.flag;
                            text = '';
                            tooltip = '';
                            order = #self.options+1;
                            callback = function() end;
                            color = Color3.new(1,1,1);
                            trans = 0;
                            open = false;
                            enabled = true;
                            objects = {};
                        };
    
                        local blacklist = {'objects'};
                        for i,v in next, data do
                            if not table.find(blacklist, i) and color[i] ~= nil then
                                color[i] = v
                            end
                        end
                        
                        table.insert(self.options, color)
    
                        if color.flag then
                            library.flags[color.flag] = color.color;
                            library.options[color.flag] = color;
                        end
    
                        --- Create Objects ---
                        do
                            local objs = color.objects;
                            local z = library.zindexOrder.window+25;
    
                            objs.holder = utility:Draw('Square', {
                                Size = newUDim2(0,21,0,17);
                                Transparency = 0;
                                ZIndex = z+6;
                                Parent = self.objects.holder;
                            })
    
                            objs.background = utility:Draw('Square', {
                                Size = newUDim2(0,15,0,8);
                                Position = newUDim2(0,4,0,5);
                                ZIndex = z+3;
                                Parent = objs.holder;
                            })
    
                            objs.gradient = utility:Draw('Image', {
                                Size = newUDim2(1,0,1,0);
                                Data = library.images.gradientp45;
                                Transparency = .25;
                                ZIndex = z+4;
                                Parent = objs.background;
                            })
    
                            objs.border1 = utility:Draw('Square', {
                                Size = newUDim2(1,2,1,2);
                                Position = newUDim2(0,-1,0,-1);
                                ThemeColor = 'Option Border 1';
                                ZIndex = z+2;
                                Parent = objs.background;
                            })
    
                            objs.border2 = utility:Draw('Square', {
                                Size = newUDim2(1,2,1,2);
                                Position = newUDim2(0,-1,0,-1);
                                ThemeColor = 'Option Border 2';
                                ZIndex = z+1;
                                Parent = objs.border1;
                            })
    
                            utility:Connection(objs.holder.MouseEnter, function()
                                objs.border1.ThemeColor = 'Accent';
                            end)
    
                            utility:Connection(objs.holder.MouseLeave, function()
                                objs.border1.ThemeColor = color.state and 'Accent' or 'Option Border 1';
                            end)
    
                            utility:Connection(objs.holder.MouseButton1Down, function()
                                color:SetOpen(not color.open);
                            end)
    
                        end
                        ----------------------

    
                        function color:SetColor(c3, nocallback)
                            if typeof(c3) == 'Color3' then
                                local h,s,v = c3:ToHSV(); c3 = fromhsv(h, clamp(s,.005,.995), clamp(v,.005,.995))
                                self.color = c3;
                                self.objects.background.Color = c3;
                                if not nocallback then
                                    self.callback(c3, self.trans);
                                end
                                if self.open then
                                    window.colorpicker:Visualize(self.color, self.trans);
                                end
                                if self.flag then
                                    library.flags[self.flag] = c3;
                                end
                            end
                        end
    
                        function color:SetTrans(trans, nocallback)
                            if typeof(trans) == 'number' then
                                self.trans = trans;
                                if not nocallback then
                                    self.callback(self.color, trans);
                                end
                                if self.open then
                                    window.colorpicker:Visualize(self.color, self.trans);
                                end
                            end
                        end
    
                        function color:SetOpen(bool)
                            if typeof(bool) == 'boolean' then
                                self.open = bool
                                if bool then
                                    if window.colorpicker.selected then
                                        window.colorpicker.selected.open = false;
                                    end
                                    window.colorpicker.selected = color
                                    -- Keep the popup anchored to the window.
                                    window.colorpicker.objects.background.Visible = true;
                                    window.colorpicker:Visualize(color.color, color.trans)
                                elseif window.colorpicker.selected == color then
                                    window.colorpicker.selected = nil;
                                    -- Keep the popup anchored to the window.
                                    window.colorpicker.objects.background.Visible = false;
                                end
                            end
                        end
    
                        tooltip(color);
                        color:SetColor(color.color, true);
                        color:SetTrans(color.trans, true);
                        self:UpdateOptions();
                        return color
                    end

                    function toggle:AddBind(data)
                        local bind = {
                            class = 'bind';
                            flag = data.flag;
                            text = '';
                            tooltip = '';
                            bind = 'none';
                            mode = 'toggle';
                            order = #self.options+1;
                            callback = function() end;
                            keycallback = function() end;
                            indicatorValue = library.keyIndicator:AddValue({value = 'value', key = 'key', enabled = false});
                            noindicator = false;
                            invertindicator = false;
                            state = false;
                            nomouse = false;
                            enabled = true;
                            binding = false;
                            objects = {};
                        };
    
                        local blacklist = {'objects'};
                        for i,v in next, data do
                            if not table.find(blacklist, i) and bind[i] ~= nil then
                                bind[i] = v
                            end
                        end
                        
                        table.insert(self.options, bind)
    
                        if bind.flag then
                            library.options[bind.flag] = bind;
                        end

                        if bind.bind == 'none' then
                            bind.state = true
                            if bind.flag then
                                library.flags[bind.flag] = bind.state;
                            end
                            bind.callback(true)
                            local display = bind.state; if bind.invertindicator then display = not bind.state; end
                            bind.indicatorValue:SetEnabled(display and not bind.noindicator);
                            bind.indicatorValue:SetKey((bind.text == nil or bind.text == '') and (bind.flag == nil and 'unknown' or bind.flag) or bind.text); -- this is so dumb
                            bind.indicatorValue:SetValue('[Always]');
                        end
    
                        --- Create Objects ---
                        do
                            local objs = bind.objects;
                            local z = library.zindexOrder.window+25;
    
                            objs.holder = utility:Draw('Square', {
                                Size = newUDim2(0,0,0,17);
                                Transparency = 0;
                                ZIndex = z+6;
                                Parent = self.objects.holder;
                            })
    
                            objs.keyText = utility:Draw('Text', {
                                ThemeColor = 'Option Text 3';
                                Size = 15;
                                Font = 2;
                                ZIndex = z+1;
                                Parent = objs.holder;
                            })
    
                            utility:Connection(objs.holder.MouseEnter, function()
                                objs.keyText.ThemeColor = 'Accent';
                            end)
    
                            utility:Connection(objs.holder.MouseLeave, function()
                                objs.keyText.ThemeColor = bind.binding and 'Accent' or 'Option Text 3';
                            end)
    
                            utility:Connection(objs.holder.MouseButton1Down, function()
                                if not bind.binding then
                                    bind:SetKeyText('...');
                                    bind.binding = true;
                                end
                            end)
    
                        end
                        ----------------------
    
                        local c
                        function bind:SetBind(keybind)
                            if c then
                                c:Disconnect();
                                if bind.flag then
                                    library.flags[bind.flag] = false;
                                end
                                bind.callback(false);
                            end
                            local keyName = 'NONE'
                            self.bind = (keybind and keybind) or keybind or self.bind
                            if self.bind == Enum.KeyCode.Backspace then
                                self.bind = 'none';

                                if bind.flag then
                                    library.flags[bind.flag] = bind.state;
                                end
                                self.callback(true)
                                local display = bind.state; if bind.invertindicator then display = not bind.state; end
                                bind.indicatorValue:SetEnabled(display and not bind.noindicator);
                            else
                                keyName = keyNames[keybind] or keybind.Name or keybind
                            end
                            if self.bind ~= 'none' then
                                bind.state = false
                                if bind.flag then
                                    library.flags[bind.flag] = bind.state;
                                end
                                self.callback(false)
                                local display = bind.state; if bind.invertindicator then display = not bind.state; end
                                bind.indicatorValue:SetEnabled(display and not bind.noindicator);
                            end
                            self.keycallback(self.bind);
                            self:SetKeyText(keyName:upper());
                            self.indicatorValue:SetKey((self.text == nil or self.text == '') and (self.flag == nil and 'unknown' or self.flag) or self.text); -- this is so dumb
                            self.indicatorValue:SetValue('['..keyName:upper()..']');
                            if self.bind == 'none' then

                            end
                            self.objects.keyText.ThemeColor = self.objects.holder.Hover and 'Accent' or 'Option Text 3';
                        end
    
                        function bind:SetKeyText(str)
                            str = tostring(str);
                            self.objects.keyText.Text = '['..str..']';
                            self.objects.keyText.Position = newUDim2(0, 2, 0, 2);
                            self.objects.holder.Size = newUDim2(0,self.objects.keyText.TextBounds.X+2,0,17)
                            toggle:UpdateOptions();
                        end
    
                        utility:Connection(inputservice.InputBegan, function(inp)
                            if inputservice:GetFocusedTextBox() then
                                return
                            elseif bind.binding then
                                local key = (table.find({Enum.UserInputType.MouseButton1, Enum.UserInputType.MouseButton2, Enum.UserInputType.MouseButton3}, inp.UserInputType) and not bind.nomouse) and inp.UserInputType
                                bind:SetBind(key or (not table.find(blacklistedKeys, inp.KeyCode)) and inp.KeyCode)
                                bind.binding = false
                            elseif not bind.binding and self.bind == 'none' then
                                bind.state = true
                                library.flags[bind.flag] = bind.state
                                local display = bind.state; if bind.invertindicator then display = not bind.state; end
                                bind.indicatorValue:SetEnabled(display and not bind.noindicator)
                            elseif (inp.KeyCode == bind.bind or inp.UserInputType == bind.bind) and not bind.binding then
                                if bind.mode == 'toggle' then
                                    bind.state = not bind.state
                                    if bind.flag then
                                        library.flags[bind.flag] = bind.state;
                                    end
                                    bind.callback(bind.state)
                                    local display = bind.state; if bind.invertindicator then display = not bind.state; end
                                    bind.indicatorValue:SetEnabled(display and not bind.noindicator);
                                elseif bind.mode == 'hold' then
                                    if bind.flag then
                                        library.flags[bind.flag] = true;
                                    end
                                    bind.indicatorValue:SetEnabled((not bind.invertindicator and true or false) and not bind.noindicator);
                                    c = utility:Connection(runservice.RenderStepped, function()
                                        if bind.callback then
                                            bind.callback(true);
                                        end
                                    end)
                                end
                            end
                        end)
    
                        utility:Connection(inputservice.InputEnded, function(inp)
                            if bind.bind ~= 'none' then
                                if inp.KeyCode == bind.bind or inp.UserInputType == bind.bind then
                                    if c then
                                        c:Disconnect();
                                        if bind.flag then
                                            library.flags[bind.flag] = false;
                                        end
                                        if bind.callback then
                                            bind.callback(false);
                                        end
                                        bind.indicatorValue:SetEnabled(bind.invertindicator and true or false);
                                    end
                                end
                            end
                        end)
    
                        tooltip(bind);
                        bind:SetBind(bind.bind);
                        self:UpdateOptions();
                        return bind
                    end

                    function toggle:AddSlider(data)
                        local slider = {
                            class = 'slider';
                            flag = data.flag;
                            suffix = '';
                            tooltip = '';
                            order = #self.options+1;
                            value = 0;
                            min = 0;
                            max = 100;
                            increment = 1;
                            callback = function() end;
                            enabled = true;
                            dragging = false;
                            focused = false;
                            objects = {};
                        };
    
                        local blacklist = {'objects', 'dragging'};
                        for i,v in next, data do
                            if not table.find(blacklist, i) and (slider[i] ~= nil and typeof(slider[i]) == typeof(v)) then
                                slider[i] = v;
                            end
                        end
                
                        table.insert(self.options, slider)

                        if slider.flag then
                            library.flags[slider.flag] = slider.value;
                            library.options[slider.flag] = slider;
                        end

                        --- Create Objects ---
                        do
                            local objs = slider.objects;
                            local z = library.zindexOrder.window+25;

                            objs.holder = utility:Draw('Square', {
                                Size = newUDim2(1,0,0,38);
                                Transparency = 0;
                                ZIndex = z+6;
                                Parent = toggle.objects.holder;
                            })

                            objs.background = utility:Draw('Square', {
                                Size = newUDim2(1,-18,0,18);
                                Position = newUDim2(0,9,1,-21);
                                ThemeColor = 'Option Background'; Transparency = 0;
                                ZIndex = z+2;
                                Parent = objs.holder;
                            })

                            objs.slider = utility:Draw('Square', {
                                Size = newUDim2(0,0,1,0);
                                ThemeColor = 'Accent'; Transparency = 0;
                                ZIndex = z+3;
                                Parent = objs.background;
                            })

                            objs.border1 = utility:Draw('Square', {
                                Size = newUDim2(1,2,1,2);
                                Position = newUDim2(0,-1,0,-1);
                                ThemeColor = 'Option Border 1';
                                Transparency = 0;
                                ZIndex = z+1;
                                Parent = objs.background;
                            })

                            objs.border2 = utility:Draw('Square', {
                                Size = newUDim2(1,2,1,2);
                                Position = newUDim2(0,-1,0,-1);
                                ThemeColor = 'Option Border 2';
                                Transparency = 0;
                                ZIndex = z;
                                Parent = objs.border1;
                            })
    
                            objs.gradient = utility:Draw('Image', {
                                Size = newUDim2(1,0,1,0);
                                Data = library.images.gradientp90;
                                Transparency = 0;
                                ZIndex = z+4;
                                Parent = objs.background;
                            })
    
                            -- Capsule strips stay smooth and remain the same color as the fill.
                            roundedSliderBar(objs.background, 'Option Background', z+2)
                            roundedSliderBar(objs.slider, 'Accent', z+3)
                            objs.thumb = utility:Draw('Square', {
                                Size = newUDim2(0, 18, 0, 18);
                                Position = newUDim2(0, -9, 0.5, -9);
                                Transparency = 0; ZIndex = z+2; Parent = objs.background;
                            })
                            roundedSliderBar(objs.thumb, 'Accent', z+3)

                            objs.text = utility:Draw('Text', {
                                Position = newUDim2(.5,0,0,0);
                                ThemeColor = 'Option Text 3';
                                Size = 15;
                                Font = 2;
                                ZIndex = z+5;
                                Outline = true;
                                Center = true;
                                Parent = objs.holder;
                            })

                            utility:Connection(objs.holder.MouseEnter, function()
                                objs.border1.ThemeColor = 'Accent';
                            end)
    
                            utility:Connection(objs.holder.MouseLeave, function()
                                objs.border1.ThemeColor = slider.dragging and 'Accent' or 'Option Border 1';
                            end)
    
                            local c;
                            local inputNumber = '';
                            utility:Connection(slider.objects.holder.MouseButton1Down, function()
                                if inputservice:IsKeyDown(Enum.KeyCode.LeftControl) then
                                    if slider.focused then
                                        slider.focused = false;
                                        c:Disconnect();
                                    else
                                        objs.text.Text = tostring(slider.value)..tostring(slider.suffix)..'/'..tostring(slider.max)..tostring(slider.suffix)..' []';
                                        slider.focused = true;
                                        inputNumber = '';
                                        c = utility:Connection(inputservice.InputBegan, function(inp)
                                            if library.numberStrings[inp.KeyCode.Name] then
                                                local number = library.numberStrings[inp.KeyCode.Name];
                                                inputNumber = inputNumber..tostring(number);
                                                objs.text.Text = string.format("%.14g", slider.value) .. tostring(slider.suffix) .. "/" .. slider.max .. tostring(slider.suffix) .. " [" .. inputNumber .. "]";
                                            elseif inp.KeyCode == Enum.KeyCode.Backspace then
                                                inputNumber = inputNumber:sub(1,-2);
                                                objs.text.Text = string.format("%.14g", slider.value)..tostring(slider.suffix)..'/'..slider.max..tostring(slider.suffix)..' ['..inputNumber..']';
                                            elseif inp.KeyCode == Enum.KeyCode.Return then
                                                slider:SetValue(tonumber(inputNumber))
                                                slider.focused = false;
                                                c:Disconnect();
                                            elseif inp.KeyCode == Enum.KeyCode.Escape then
                                                slider:SetValue(slider.value, true)
                                                slider.focused = false;
                                                c:Disconnect();
                                            end
                                        end)
                                    end
                                else
                                    slider.dragging = true;
                                    library.draggingSlider = slider;
                                end
                            end)
    
                            utility:Connection(button1up, function()
                                objs.border1.ThemeColor = objs.holder.Hover and 'Accent' or 'Option Border 1';
                                slider.dragging = false;
                                library.draggingSlider = nil;
                            end)
    
                        end
                        ----------------------
    
                        function slider:SetValue(value, nocallback)
                            if typeof(value) == 'number' then
                                local newValue = clamp(self.increment * floor(value / self.increment + 0.5), self.min, self.max);
                                local size, pos = self.objects.slider.Size, self.objects.slider.Position;
    
                                local span = math.max(self.max - self.min, 1e-9)
                                local zero = self.min < 0 and clamp((0 - self.min) / span, 0, 1) or 0
                                local valuePos = (newValue - self.min) / span
                                size = newUDim2(math.abs(valuePos - zero), 0, 1, 0)
                                pos = newUDim2(math.min(valuePos, zero), 0, 0, 0)
    
                                utility:Tween(self.objects.slider, 'Size', size, .05, Enum.EasingDirection.Out, Enum.EasingStyle.Quad);
                                utility:Tween(self.objects.slider, 'Position', pos, .05, Enum.EasingDirection.Out, Enum.EasingStyle.Quad);
                            utility:Tween(self.objects.thumb, 'Position', newUDim2(valuePos, -9, 0.5, -9), .08, Enum.EasingDirection.Out, Enum.EasingStyle.Quad);
    
                                self.value = newValue;
                                library.flags[self.flag] = newValue;
                                self.objects.text.Text = string.format("%.14g",newValue)..tostring(self.suffix)..'/'..self.max..tostring(self.suffix);
                                self.objects.text.ThemeColor = (self.min < 0 and newValue == 0 or newValue == self.min)  and (self.risky and 'Risky Text' or 'Option Text 3') or (self.risky and 'Risky Text Enabled' or 'Option Text 1');
    
                                if not nocallback then
                                    self.callback(newValue);
                                end
    
                            end
                        end

                        tooltip(slider);
                        slider:SetValue(slider.value, true);
                        self:UpdateOptions();
                        return slider
                    end

                    function toggle:AddList(data)
                        local list = {
                            class = 'list';
                            flag = data.flag;
                            text = '';
                            selected = '';
                            tooltip = '';
                            order = #self.options+1;
                            callback = function() end;
                            enabled = true;
                            multi = false;
                            open = false;
                            values = {};
                            objects = {};
                        }
    
                        table.insert(self.options, list);
    
                        local blacklist = {'objects'};
                        for i,v in next, data do
                            if not table.find(blacklist, i) then
                                list[i] = v
                            end
                        end
    
                        if list.flag then
                            library.flags[list.flag] = list.selected;
                            library.options[list.flag] = list;
                        end
    
                        -- Create Objects --
                        do
                            local objs = list.objects;
                            local z = library.zindexOrder.window+25;
    
                            objs.holder = utility:Draw('Square', {
                                Size = newUDim2(1,0,0,22);
                                Transparency = 0;
                                ZIndex = z+6;
                                Parent = toggle.objects.holder;
                            })
    
                            objs.background = utility:Draw('Square', {
                                Size = newUDim2(1,-4,1,-8);
                                Position = newUDim2(0,2,0,4);
                                ThemeColor = 'Option Background';
                                ZIndex = z+2;
                                Parent = objs.holder;
                            })
    
                            objs.border1 = utility:Draw('Square', {
                                Size = newUDim2(1,2,1,2);
                                Position = newUDim2(0,-1,0,-1);
                                ThemeColor = 'Option Border 1';
                                ZIndex = z+1;
                                Parent = objs.background;
                            })
    
                            objs.border2 = utility:Draw('Square', {
                                Size = newUDim2(1,2,1,2);
                                Position = newUDim2(0,-1,0,-1);
                                ThemeColor = 'Option Border 2';
                                ZIndex = z;
                                Parent = objs.border1;
                            })
    
                            objs.gradient = utility:Draw('Image', {
                                Size = newUDim2(1,0,1,0);
                                Data = library.images.gradientp90;
                                Transparency = .65;
                                ZIndex = z+4;
                                Parent = objs.background;
                            })
    
                            objs.inputText = utility:Draw('Text', {
                                Position = newUDim2(0,4,0,0);
                                ThemeColor = 'Option Text 2';
                                Text = 'none',
                                Size = 15;
                                Font = 2;
                                ZIndex = z+5;
                                Outline = true;
                                Parent = objs.background;
                            })
    
                            objs.openText = utility:Draw('Text', {
                                Position = newUDim2(1,-10,0,0);
                                ThemeColor = 'Option Text 3';
                                Text = '+';
                                Size = 15;
                                Font = 2;
                                ZIndex = z+5;
                                Outline = true;
                                Parent = objs.background;
                            })
    
                            utility:Connection(objs.holder.MouseEnter, function()
                                objs.border1.ThemeColor = 'Accent';
                            end)
    
                            utility:Connection(objs.holder.MouseLeave, function()
                                objs.border1.ThemeColor = 'Option Border 1';
                            end)
    
                            utility:Connection(objs.holder.MouseButton1Down, function()
                                if list.open then
                                    list.open = false;
                                    objs.openText.Text = '+';
                                    if window.dropdown.selected == list then
                                        window.dropdown.selected = nil;
                                        window.dropdown.objects.background.Visible = false;
                                    end
                                else
                                    if window.dropdown.selected ~= nil then
                                        window.dropdown.selected.open = false
                                    end
                                    list.open = true;
                                    objs.openText.Text = '-';
                                    window.dropdown.selected = list;
                                    window.dropdown.objects.background.Visible = true;
                                    window.dropdown.objects.background.Parent = objs.holder;
                                    window.dropdown:Refresh();
                                end
                            end)
    
    
                        end
                        --------------------
    
                        function list:Select(option, nocallback)
                            option = typeof(option) == 'table' and (self.multi == true and option or (#option == 0 and nil or option[1])) or self.multi == true and {option} or option;
                            if option ~= nil then
                                self.selected = option;
                                local text = typeof(option) == 'table' and (#option == 0 and "none" or table.concat(option, ', ')) or tostring(option);
                                local label = self.objects.inputText
                                label.Text = text;
                                if label.TextBounds.X > self.objects.background.Object.Size.X - 10 then
                                    local split = text:split('');
                                    for i = 1,#split do
                                        label.Text = table.concat(split, '', 1, i)
                                        if label.TextBounds.X > self.objects.background.Object.Size.X - 10 then
                                            label.Text = label.Text:sub(1,-6)..'...';
                                            break
                                        end
                                    end
                                end
                                if self.flag then
                                    library.flags[self.flag] = self.selected
                                end
                                if not nocallback then
                                    self.callback(self.selected);
                                end
                            end
                        end
    
                        function list:AddValue(value)
                            table.insert(list.values, tostring(value));
                            if window.dropdown.selected == list then
                                window.dropdown:Refresh()
                            end
                        end
    
                        function list:RemoveValue(value)
                            if table.find(list.values, value) then
                                table.remove(list.values, table.find(list.values, value));
                                if window.dropdown.selected == list then
                                    window.dropdown:Refresh()
                                end
                            end
                        end
    
                        function list:ClearValues()
                            table.clear(list.values);
                            if window.dropdown.selected == list then
                                window.dropdown:Refresh()
                            end
                        end
    
                        tooltip(list);
                        list:Select((data.value or data.selected) or (list.multi and 'none' or list.values[1]), true);
                        self:UpdateOptions();
                        return list
                    end

                    tooltip(toggle);
                    toggle:SetText(toggle.text);
                    toggle:SetState(toggle.state, true);
                    self:UpdateOptions();
                    return toggle
                end

                -- // Slider
                function section:AddSlider(data)
                    local slider = {
                        class = 'slider';
                        flag = data.flag;
                        text = '';
                        tooltip = '';
                        suffix = '';
                        order = #self.options+1;
                        value = 0;
                        min = 0;
                        max = 100;
                        increment = 1;
                        callback = function() end;
                        enabled = true;
                        dragging = false;
                        focused = false;
                        risky = false;
                        objects = {};
                    };

                    local blacklist = {'objects', 'dragging'};
                    for i,v in next, data do
                        if not table.find(blacklist, i) and (slider[i] ~= nil and typeof(slider[i]) == typeof(v)) then
                            slider[i] = v;
                        end
                    end
                    
                    table.insert(self.options, slider)

                    if slider.flag then
                        library.flags[slider.flag] = slider.value;
                        library.options[slider.flag] = slider;
                    end

                    --- Create Objects ---
                    do
                        local objs = slider.objects;
                        local z = library.zindexOrder.window+25;

                        objs.holder = utility:Draw('Square', {
                            Size = newUDim2(1,0,0,43);
                            Transparency = 0;
                            ZIndex = z+4;
                            Parent = section.objects.optionholder;
                        })

                        objs.background = utility:Draw('Square', {
                            Size = newUDim2(1,-18,0,18);
                            Position = newUDim2(0,9,1,-21);
                            ThemeColor = 'Option Background'; Transparency = 0;
                            ZIndex = z+2;
                            Parent = objs.holder;
                        })

                        objs.slider = utility:Draw('Square', {
                            Size = newUDim2(0,0,1,0);
                            ThemeColor = 'Accent'; Transparency = 0;
                            ZIndex = z+3;
                            Parent = objs.background;
                        })

                        objs.border1 = utility:Draw('Square', {
                            Size = newUDim2(1,2,1,2);
                            Position = newUDim2(0,-1,0,-1);
                            ThemeColor = 'Option Border 1';
                            Transparency = 0;
                            ZIndex = z+1;
                            Parent = objs.background;
                        })

                        objs.border2 = utility:Draw('Square', {
                            Size = newUDim2(1,2,1,2);
                            Position = newUDim2(0,-1,0,-1);
                            ThemeColor = 'Option Border 2';
                            Transparency = 0;
                            ZIndex = z;
                            Parent = objs.border1;
                        })

                        objs.gradient = utility:Draw('Image', {
                            Size = newUDim2(1,0,1,0);
                            Data = library.images.gradientp90;
                            Transparency = 0;
                            ZIndex = z+4;
                            Parent = objs.background;
                        })

                        -- Capsule strips stay smooth and remain the same color as the fill.
                        roundedSliderBar(objs.background, 'Option Background', z+2)
                        roundedSliderBar(objs.slider, 'Accent', z+3)
                        objs.thumb = utility:Draw('Square', {
                            Size = newUDim2(0, 18, 0, 18);
                            Position = newUDim2(0, -9, 0.5, -9);
                            Transparency = 0; ZIndex = z+2; Parent = objs.background;
                        })
                        roundedSliderBar(objs.thumb, 'Accent', z+3)

                        objs.text = utility:Draw('Text', {
                            Position = newUDim2(0,2,0,1);
                            ThemeColor = 'Option Text 3';
                            Size = 15;
                            Font = 2;
                            ZIndex = z+1;
                            Outline = true;
                            Parent = objs.holder;
                        })

                        objs.plusDetector = utility:Draw('Square', {
                            Size = newUDim2(0,14,0,14);
                            Position = newUDim2(1,-28,0,1);
                            Transparency = 0;
                            ZIndex = z+5;
                            Parent = objs.holder;
                        })

                        objs.minusDetector = utility:Draw('Square', {
                            Size = newUDim2(0,14,0,14);
                            Position = newUDim2(1,-14,0,1);
                            Transparency = 0;
                            ZIndex = z+5;
                            Parent = objs.holder;
                        })

                        objs.plusText = utility:Draw('Text', {
                            Position = newUDim2(.5,0,0,-1);
                            ThemeColor = 'Option Text 3';
                            Text = '+';
                            Size = 15;
                            Font = 2;
                            ZIndex = z+4;
                            Center = true;
                            Outline = true;
                            Parent = objs.plusDetector;
                        })

                        objs.minusText = utility:Draw('Text', {
                            Position = newUDim2(.5,0,0,-1);
                            ThemeColor = 'Option Text 3';
                            Text = '-';
                            Size = 15;
                            Font = 2;
                            ZIndex = z+4;
                            Center = true;
                            Outline = true;
                            Parent = objs.minusDetector;
                        })

                        utility:Connection(objs.holder.MouseEnter, function()
                            objs.border1.ThemeColor = 'Accent';
                        end)

                        utility:Connection(objs.holder.MouseLeave, function()
                            objs.border1.ThemeColor = slider.dragging and 'Accent' or 'Option Border 1';
                        end)

                        utility:Connection(slider.objects.plusDetector.MouseButton1Down,function()
                            slider:SetValue(slider.value + (inputservice:IsKeyDown(Enum.KeyCode.LeftShift) and 10 or slider.increment))
                        end)
    
                        utility:Connection(slider.objects.minusDetector.MouseButton1Down,function()
                            slider:SetValue(slider.value - (inputservice:IsKeyDown(Enum.KeyCode.LeftShift) and 10 or slider.increment))
                        end)


                        local c;
                        local inputNumber = '';
                        utility:Connection(slider.objects.holder.MouseButton1Down, function()
                            if inputservice:IsKeyDown(Enum.KeyCode.LeftControl) then
                                if slider.focused then
                                    slider.focused = false;
                                    c:Disconnect();
                                else
                                    objs.text.Text = slider.text..': '..tostring(slider.value)..tostring(slider.suffix)..' []';
                                    slider.focused = true;
                                    inputNumber = '';
                                    c = utility:Connection(inputservice.InputBegan, function(inp)
                                        if library.numberStrings[inp.KeyCode.Name] then
                                            local number = library.numberStrings[inp.KeyCode.Name];
                                            inputNumber = inputNumber..tostring(number);
                                            objs.text.Text = slider.text..': '..string.format("%.14g",slider.value)..tostring(slider.suffix)..' ['..inputNumber..']';
                                        elseif inp.KeyCode == Enum.KeyCode.Backspace then
                                            inputNumber = inputNumber:sub(1,-2);
                                            objs.text.Text = slider.text..': '..string.format("%.14g",slider.value)..tostring(slider.suffix)..' ['..inputNumber..']';
                                        elseif inp.KeyCode == Enum.KeyCode.Return then
                                            slider:SetValue(tonumber(inputNumber))
                                            slider.focused = false;
                                            c:Disconnect();
                                        elseif inp.KeyCode == Enum.KeyCode.Escape then
                                            slider:SetValue(slider.value, true)
                                            slider.focused = false;
                                            c:Disconnect();
                                        end
                                    end)

                                end


                            else
                                slider.dragging = true;
                                library.draggingSlider = slider;
                            end
                        end)

                        utility:Connection(button1up, function()
                            objs.border1.ThemeColor = objs.holder.Hover and 'Accent' or 'Option Border 1';
                            slider.dragging = false;
                            library.draggingSlider = nil;
                        end)

                    end
                    ----------------------

                    function slider:SetValue(value, nocallback)
                        if typeof(value) == 'number' then
                            local newValue = clamp(self.increment * floor(value / self.increment + 0.5), self.min, self.max);
                            local size, pos = self.objects.slider.Size, self.objects.slider.Position;

                            local span = math.max(self.max - self.min, 1e-9)
                            local zero = self.min < 0 and clamp((0 - self.min) / span, 0, 1) or 0
                            local valuePos = (newValue - self.min) / span
                            size = newUDim2(math.abs(valuePos - zero), 0, 1, 0)
                            pos = newUDim2(math.min(valuePos, zero), 0, 0, 0)

                            utility:Tween(self.objects.slider, 'Size', size, .05, Enum.EasingDirection.Out, Enum.EasingStyle.Quad);
                            utility:Tween(self.objects.slider, 'Position', pos, .05, Enum.EasingDirection.Out, Enum.EasingStyle.Quad);
                            utility:Tween(self.objects.thumb, 'Position', newUDim2(valuePos, -9, 0.5, -9), .08, Enum.EasingDirection.Out, Enum.EasingStyle.Quad);

                            self.value = newValue;
                            library.flags[self.flag] = newValue;
                            self.objects.text.Text = slider.text..': '..string.format("%.14g",newValue)..tostring(self.suffix);
                            self.objects.text.ThemeColor = (self.min < 0 and newValue == 0 or newValue == self.min)  and (self.risky and 'Risky Text' or 'Option Text 3') or (self.risky and 'Risky Text Enabled' or 'Option Text 1');

                            if not nocallback then
                                self.callback(newValue);
                            end

                        end
                    end

                    function slider:SetText(str)
                        if typeof(str) == 'string' then
                            self.text = str;
                            self.objects.text.Text = str..': '..tostring(self.value)..tostring(self.suffix);
                        end
                    end

                    tooltip(slider);
                    slider:SetText(slider.text);
                    slider:SetValue(slider.value, true);
                    self:UpdateOptions();
                    return slider
                end

                -- // Button
                function section:AddButton(data)
                    local button = {
                        class = 'button';
                        flag = data.flag;
                        text = '';
                        suffix = '';
                        tooltip = '';
                        order = #self.options+1;
                        callback = function() end;
                        confirm = false;
                        enabled = true;
                        risky = false;
                        objects = {};
                        subbuttons = {};
                    };

                    local blacklist = {'objects'};
                    for i,v in next, data do
                        if not table.find(blacklist, i) and button[i] ~= nil then
                            button[i] = v;
                        end
                    end
        
                    table.insert(self.options, button)

                    if button.flag then
                        library.options[button.flag] = button;
                    end

                    --- Create Objects ---
                    do
                        local objs = button.objects;
                        local z = library.zindexOrder.window+25;

                        objs.holder = utility:Draw('Square', {
                            Size = newUDim2(1,0,0,22);
                            Transparency = 0;
                            ZIndex = z+4;
                            Parent = section.objects.optionholder;
                        })

                        objs.background = utility:Draw('Square', {
                            Size = newUDim2(1,-4,0,14);
                            Position = newUDim2(0,2,0,4);
                            ThemeColor = 'Option Background';
                            ZIndex = z+2;
                            Parent = objs.holder;
                        })

                        objs.border1 = utility:Draw('Square', {
                            Size = newUDim2(1,2,1,2);
                            Position = newUDim2(0,-1,0,-1);
                            ThemeColor = 'Option Border 1';
                            ZIndex = z+1;
                            Parent = objs.background;
                        })

                        objs.border2 = utility:Draw('Square', {
                            Size = newUDim2(1,2,1,2);
                            Position = newUDim2(0,-1,0,-1);
                            ThemeColor = 'Option Border 2';
                            ZIndex = z;
                            Parent = objs.border1;
                        })

                        objs.gradient = utility:Draw('Image', {
                            Size = newUDim2(1,0,1,0);
                            Data = library.images.gradientp90;
                            Transparency = .65;
                            ZIndex = z+3;
                            Parent = objs.background;
                        })

                        objs.text = utility:Draw('Text', {
                            Position = newUDim2(.5,0,0,0);
                            ThemeColor = 'Option Text 3';
                            Size = 15;
                            Font = 2;
                            ZIndex = z+4;
                            Outline = true;
                            Center = true;
                            Parent = objs.background;
                        })

                        utility:Connection(objs.holder.MouseEnter, function()
                            objs.border1.ThemeColor = 'Accent';
                        end)

                        utility:Connection(objs.holder.MouseLeave, function()
                            objs.border1.ThemeColor = 'Option Border 1';
                            objs.text.ThemeColor = self.risky and 'Risky Text' or 'Option Text 3';
                            objs.background.ThemeColor = 'Option Background';
                            objs.background.ThemeColorOffset = 0;
                        end)

                        utility:Connection(objs.holder.MouseButton1Up, function()
                            objs.text.ThemeColor = self.risky and 'Risky Text' or  'Option Text 3';
                            objs.background.ThemeColor = 'Option Background';
                            objs.background.ThemeColorOffset = 0;
                        end)

                        local clicked, counting = false, false
                        utility:Connection(objs.holder.MouseButton1Down, function()
                            objs.text.ThemeColor = self.risky and 'Risky Text Enabled' or 'Option Text 2';
                            objs.background.ThemeColor = 'Accent';
                            objs.background.ThemeColorOffset = -95;

                            task.spawn(function() -- this is ugly and i do not care :)
                                if button.confirm then
                                    if clicked then
                                        clicked = false
                                        counting = false
                                        objs.text.Text = button.text
                                        button.callback()
                                    else
                                        clicked = true
                                        counting = true
                                        for i = 3,1,-1 do
                                            if not counting then
                                                break
                                            end
                                            objs.text.Text = 'Confirm '..button.text..'? '..tostring(i)
                                            wait(1)
                                        end
                                        clicked = false
                                        counting = false
                                        objs.text.Text = button.text
                                    end
                                else
                                    button.callback()
                                end
                            end)

                        end)

                    end
                    ----------------------
                    function button:AddButton(data)
                        local button = {
                            class = 'button';
                            flag = data.flag;
                            text = '';
                            suffix = '';
                            tooltip = '';
                            order = #self.subbuttons+1;
                            callback = function() end;
                            confirm = false;
                            enabled = true;
                            objects = {};
                        };
    
                        local blacklist = {'objects'};
                        for i,v in next, data do
                            if not table.find(blacklist, i) and button[i] ~= nil then
                                button[i] = v;
                            end
                        end
            
                        table.insert(self.subbuttons, button)
    
                        if button.flag then
                            library.options[button.flag] = button;
                        end
    
                        --- Create Objects ---
                        do
                            local objs = button.objects;
                            local z = library.zindexOrder.window+25;
    
                            objs.holder = utility:Draw('Square', {
                                Size = newUDim2(1,0,1,0);
                                Transparency = 0;
                                ZIndex = z+5;
                                Parent = self.objects.holder;
                            })
    
                            objs.background = utility:Draw('Square', {
                                Size = newUDim2(1,-4,1,-8);
                                Position = newUDim2(0,2,0,4);
                                ThemeColor = 'Option Background';
                                ZIndex = z+2;
                                Parent = objs.holder;
                            })
    
                            objs.border1 = utility:Draw('Square', {
                                Size = newUDim2(1,2,1,2);
                                Position = newUDim2(0,-1,0,-1);
                                ThemeColor = 'Option Border 1';
                                ZIndex = z+1;
                                Parent = objs.background;
                            })
    
                            objs.border2 = utility:Draw('Square', {
                                Size = newUDim2(1,2,1,2);
                                Position = newUDim2(0,-1,0,-1);
                                ThemeColor = 'Option Border 2';
                                ZIndex = z;
                                Parent = objs.border1;
                            })
    
                            objs.gradient = utility:Draw('Image', {
                                Size = newUDim2(1,0,1,0);
                                Data = library.images.gradientp90;
                                Transparency = .65;
                                ZIndex = z+3;
                                Parent = objs.background;
                            })
    
                            objs.text = utility:Draw('Text', {
                                Position = newUDim2(.5,0,0,0);
                                ThemeColor = 'Option Text 3';
                                Size = 15;
                                Font = 2;
                                ZIndex = z+4;
                                Outline = true;
                                Center = true;
                                Parent = objs.background;
                            })
    
                            utility:Connection(objs.holder.MouseEnter, function()
                                objs.border1.ThemeColor = 'Accent';
                            end)
    
                            utility:Connection(objs.holder.MouseLeave, function()
                                objs.border1.ThemeColor = 'Option Border 1';
                                objs.text.ThemeColor = self.risky and 'Risky Text' or 'Option Text 3';
                                objs.background.ThemeColor = 'Option Background';
                                objs.background.ThemeColorOffset = 0;
                            end)
    
                            utility:Connection(objs.holder.MouseButton1Up, function()
                                objs.text.ThemeColor = self.risky and 'Risky Text' or 'Option Text 3';
                                objs.background.ThemeColor = 'Option Background';
                                objs.background.ThemeColorOffset = 0;
                            end)
    
                            local clicked, counting = false, false
                            utility:Connection(objs.holder.MouseButton1Down, function()
                                objs.text.ThemeColor = self.risky and 'Risky Text Enabled' or 'Option Text 2';
                                objs.background.ThemeColor = 'Accent';
                                objs.background.ThemeColorOffset = -95;
    
                                task.spawn(function() -- this is ugly and i do not care :)
                                    if button.confirm then
                                        if clicked then
                                            clicked = false
                                            counting = false
                                            objs.text.Text = button.text
                                            button.callback()
                                        else
                                            clicked = true
                                            counting = true
                                            for i = 3,1,-1 do
                                                if not counting then
                                                    break
                                                end
                                                objs.text.Text = 'Confirm '..button.text..'? '..tostring(i)
                                                wait(1)
                                            end
                                            clicked = false
                                            counting = false
                                            objs.text.Text = button.text
                                        end
                                    else
                                        button.callback()
                                    end
                                end)
    
                            end)
    
                        end
                        ----------------------
    
                        function button:SetText(str)
                            if typeof(str) == 'string' then
                                self.text = str;
                                self.objects.text.Text = str;
                            end
                        end
    
                        tooltip(button);
                        button:SetText(button.text);
                        self:UpdateOptions();
                        return button
                    end
                    ----------------------

                    function button:UpdateOptions() -- this so dumb XD
                        local buttons = 1 + #self.subbuttons;
                        local buttonSize = (1 / buttons) - .005;
                        self.objects.background.Size = newUDim2(buttonSize,-4,0,14);
                        for i,v in next, self.subbuttons do
                            v.objects.holder.Size = newUDim2(buttonSize,0,1,0);
                            v.objects.holder.Position = newUDim2(i * buttonSize + .01, 0, 0, 0)
                        end
                    end

                    function button:SetText(str)
                        if typeof(str) == 'string' then
                            self.text = str;
                            self.objects.text.Text = str;
                        end
                    end

                    tooltip(button);
                    button:SetText(button.text);
                    self:UpdateOptions();
                    return button
                end

                -- // Separator
                function section:AddSeparator(data)
                    local separator = {
                        class = 'separator';
                        flag = data.flag;
                        text = '';
                        order = #self.options+1;
                        enabled = true;
                        objects = {};
                    };

                    local blacklist = {'objects', 'dragging'};
                    for i,v in next, data do
                        if not table.find(blacklist, i) and (separator[i] ~= nil and typeof(separator[i]) == typeof(v)) then
                            separator[i] = v;
                        end
                    end
        
                    table.insert(self.options, separator)

                    --- Create Objects ---
                    do
                        local objs = separator.objects;
                        local z = library.zindexOrder.window+25;

                        objs.holder = utility:Draw('Square', {
                            Size = newUDim2(1,0,0,18);
                            Transparency = 0;
                            ZIndex = z;
                            Parent = section.objects.optionholder;
                        })

                        objs.line1 = utility:Draw('Square', {
                            Position = newUDim2(0,0,0,1);
                            ThemeColor = 'Option Background';
                            ZIndex = z+1;
                            Parent = objs.holder;
                        })

                        objs.line2 = utility:Draw('Square', {
                            Position = newUDim2(0,0,0,1);
                            ThemeColor = 'Option Background';
                            ZIndex = z+1;
                            Parent = objs.holder;
                        })

                        objs.border1 = utility:Draw('Square', {
                            Size = newUDim2(1,2,1,2);
                            Position = newUDim2(0,-1,0,-1);
                            ThemeColor = 'Option Border 2';
                            ZIndex = z;
                            Parent = objs.line1;
                        })

                        objs.border2 = utility:Draw('Square', {
                            Size = newUDim2(1,2,1,2);
                            Position = newUDim2(0,-1,0,-1);
                            ThemeColor = 'Option Border 2';
                            ZIndex = z;
                            Parent = objs.line2;
                        })

                        objs.text = utility:Draw('Text', {
                            Position = newUDim2(.5,0,0,1);
                            ThemeColor = 'Option Text 2';
                            Size = 15;
                            Font = 2;
                            ZIndex = z;
                            Outline = true;
                            Center = true;
                            Parent = objs.holder;
                        })

                    end
                    ----------------------

                    function separator:SetText(str)
                        if typeof(str) == 'string' then
                            self.text = str;
                            self.objects.text.Text = str;
                            local xScale = ( 1- utility:ConvertNumberRange(self.objects.text.TextBounds.X, 0, self.objects.holder.Object.Size.X, 0, 1)) / 2 - (str == '' and 0 or .04)
                            self.objects.line1.Size = newUDim2(xScale, 0, 0, 1)
                            self.objects.line2.Size = newUDim2(xScale, 0, 0, 1)
                            self.objects.line1.Position = newUDim2(0,1,.5,-1)
                            self.objects.line2.Position = newUDim2(1 - self.objects.line2.Size.X.Scale,-1,.5,-1)
                        end
                    end

                    separator:SetText(separator.text);
                    self:UpdateOptions();
                    return separator
                end

                -- // Color Picker
                function section:AddColor(data)
                    local color = {
                        class = 'color';
                        flag = data.flag;
                        text = '';
                        tooltip = '';
                        order = #self.options+1;
                        callback = function() end;
                        color = Color3.new(1,1,1);
                        trans = 0;
                        open = false;
                        enabled = true;
                        risky = false;
                        objects = {};
                    };

                    local blacklist = {'objects'};
                    for i,v in next, data do
                        if not table.find(blacklist, i) and color[i] ~= nil then
                            color[i] = v
                        end
                    end
                    
                    table.insert(self.options, color)

                    if color.flag then
                        library.flags[color.flag] = color.color;
                        library.options[color.flag] = color;
                    end

                    --- Create Objects ---
                    do
                        local objs = color.objects;
                        local z = library.zindexOrder.window+25;

                        objs.holder = utility:Draw('Square', {
                            Size = newUDim2(1,0,0,19);
                            Transparency = 0;
                            ZIndex = z+5;
                            Parent = section.objects.optionholder;
                        })

                        objs.background = utility:Draw('Square', {
                            Size = newUDim2(0,15,0,8);
                            Position = newUDim2(1,-16,0,5);
                            ZIndex = z+3;
                            Parent = objs.holder;
                        })

                        objs.gradient = utility:Draw('Image', {
                            Size = newUDim2(1,0,1,0);
                            Data = library.images.gradientp45;
                            Transparency = .25;
                            ZIndex = z+4;
                            Parent = objs.background;
                        })

                        objs.border1 = utility:Draw('Square', {
                            Size = newUDim2(1,2,1,2);
                            Position = newUDim2(0,-1,0,-1);
                            ThemeColor = 'Option Border 1';
                            ZIndex = z+2;
                            Parent = objs.background;
                        })

                        objs.border2 = utility:Draw('Square', {
                            Size = newUDim2(1,2,1,2);
                            Position = newUDim2(0,-1,0,-1);
                            ThemeColor = 'Option Border 2';
                            ZIndex = z+1;
                            Parent = objs.border1;
                        })

                        objs.text = utility:Draw('Text', {
                            Position = newUDim2(0,2,0,2);
                            ThemeColor = color.risky and 'Risky Text Enabled' or 'Option Text 3';
                            Size = 15;
                            Font = 2;
                            ZIndex = z+1;
                            Outline = true;
                            Parent = objs.holder;
                        })

                        utility:Connection(objs.holder.MouseEnter, function()
                            objs.border1.ThemeColor = 'Accent';
                        end)

                        utility:Connection(objs.holder.MouseLeave, function()
                            objs.border1.ThemeColor = color.state and 'Accent' or 'Option Border 1';
                        end)

                        utility:Connection(objs.holder.MouseButton1Down, function()
                            color:SetOpen(not color.open);
                        end)

                    end
                    ----------------------

                    function color:SetText(str)
                        if typeof(str) == 'string' then
                            self.text = str;
                            self.objects.text.Text = str;
                        end
                    end

                    function color:SetColor(c3, nocallback)
                        if typeof(c3) == 'Color3' then
                            local h,s,v = c3:ToHSV(); c3 = fromhsv(h, clamp(s,.005,.995), clamp(v,.005,.995));
                            self.color = c3;
                            self.objects.background.Color = c3;
                            if not nocallback then
                                self.callback(c3, self.trans);
                            end
                            if self.open then
                                window.colorpicker:Visualize(self.color, self.trans);
                            end
                            if self.flag then
                                library.flags[self.flag] = c3;
                            end
                        end
                    end

                    function color:SetTrans(trans, nocallback)
                        if typeof(trans) == 'number' then
                            self.trans = trans;
                            if not nocallback then
                                self.callback(self.color, trans);
                            end
                            if self.open then
                                window.colorpicker:Visualize(self.color, self.trans);
                            end
                        end
                    end

                    function color:SetOpen(bool)
                        if typeof(bool) == 'boolean' then
                            self.open = bool
                            if bool then
                                if window.colorpicker.selected then
                                    window.colorpicker.selected.open = false;
                                end
                                window.colorpicker.selected = color
                                -- Keep the popup anchored to the window.
                                window.colorpicker.objects.background.Visible = true;
                                window.colorpicker:Visualize(color.color, color.trans)
                            elseif window.colorpicker.selected == color then
                                window.colorpicker.selected = nil;
                                -- Keep the popup anchored to the window.
                                window.colorpicker.objects.background.Visible = false;
                            end
                        end
                    end

                    tooltip(color);
                    color:SetText(color.text);
                    color:SetColor(color.color, true);
                    color:SetTrans(color.trans, true);
                    self:UpdateOptions();
                    return color
                end

                -- // Text Box
                function section:AddBox(data)
                    local box = {
                        class = 'box';
                        flag = data.flag;
                        text = '';
                        input = '';
                        order = #self.options+1;
                        callback = function() end;
                        enabled = true;
                        focused = false;
                        risky = false;
                        objects = {};
                    };

                    local blacklist = {'objects', 'dragging'};
                    for i,v in next, data do
                        if not table.find(blacklist, i) and box[i] ~= nil then
                            box[i] = v;
                        end
                    end
                    
                    table.insert(self.options, box)

                    if box.flag then
                        library.flags[box.flag] = box.input;
                        library.options[box.flag] = box;
                    end

                    --- Create Objects ---
                    do
                        local objs = box.objects;
                        local z = library.zindexOrder.window+25;

                        objs.holder = utility:Draw('Square', {
                            Size = newUDim2(1,0,0,37);
                            Transparency = 0;
                            ZIndex = z+4;
                            Parent = section.objects.optionholder;
                        })

                        objs.background = utility:Draw('Square', {
                            Size = newUDim2(1,-4,0,15);
                            Position = newUDim2(0,2,1,-17);
                            ThemeColor = 'Option Background';
                            ZIndex = z+2;
                            Parent = objs.holder;
                        })

                        objs.border1 = utility:Draw('Square', {
                            Size = newUDim2(1,2,1,2);
                            Position = newUDim2(0,-1,0,-1);
                            ThemeColor = 'Option Border 1';
                            ZIndex = z+1;
                            Parent = objs.background;
                        })

                        objs.border2 = utility:Draw('Square', {
                            Size = newUDim2(1,2,1,2);
                            Position = newUDim2(0,-1,0,-1);
                            ThemeColor = 'Option Border 2';
                            ZIndex = z;
                            Parent = objs.border1;
                        })

                        objs.gradient = utility:Draw('Image', {
                            Size = newUDim2(1,0,1,0);
                            Data = library.images.gradientp90;
                            Transparency = .65;
                            ZIndex = z+4;
                            Parent = objs.background;
                        })

                        objs.text = utility:Draw('Text', {
                            Position = newUDim2(0,2,0,2);
                            ThemeColor = box.risky and 'Risky Text Enabled' or 'Option Text 2';
                            Size = 15;
                            Font = 2;
                            ZIndex = z+1;
                            Outline = true;
                            Parent = objs.holder;
                        })

                        objs.inputText = utility:Draw('Text', {
                            Position = newUDim2(0,2,0,0);
                            ThemeColor = 'Option Text 2';
                            Size = 15;
                            Font = 2;
                            ZIndex = z+5;
                            Outline = true;
                            Parent = objs.background;
                        })

                        utility:Connection(objs.holder.MouseEnter, function()
                            objs.border1.ThemeColor = 'Accent';
                        end)

                        utility:Connection(objs.holder.MouseLeave, function()
                            objs.border1.ThemeColor = 'Option Border 1';
                        end)

                        utility:Connection(objs.holder.MouseButton1Down, function()
                            if box.focused then
                                box:ReleaseFocus();
                                actionservice:UnbindAction('FreezeMovement');
                            else
                                box:CaptureFocus(inputservice:IsKeyDown(Enum.KeyCode.LeftControl));
                                if inputservice:IsKeyDown(Enum.KeyCode.LeftControl) then
                                    objs.inputText.Text = '';
                                end
                            end
                        end)

                    end
                    ----------------------

                    function box:SetText(str)
                        if typeof(str) == 'string' then
                            self.text = str;
                            self.objects.text.Text = str;
                        end
                    end

                    function box:SetInput(str, nocallback)
                        if typeof(str) == 'string' then
                            self.input = str;
                            self.objects.inputText.Text = str;
                            if not nocallback then
                                self.callback(str);
                            end
                            if self.flag then
                                library.flags[self.flag] = str;
                            end
                        end
                    end

                    local c
                    local input = box.input;
                    function box:CaptureFocus(clear)
                        box.focused = true

                        if clear then
                            input = '';
                        end

                        self.objects.inputText.ThemeColor = 'Option Text 1';
                        c = utility:Connection(inputservice.InputBegan, function(inp)
                            if inp.KeyCode == Enum.KeyCode.Return or inp.UserInputType == Enum.UserInputType.MouseButton1 then
                                box:ReleaseFocus(true);
                            elseif inp.KeyCode == Enum.KeyCode.Escape then
                                input = self.input
                                self.objects.inputText.Text = input;
                                box:ReleaseFocus();
                            elseif inp.KeyCode == Enum.KeyCode.Backspace then
                                input = input:sub(1,-2);
                                self.objects.inputText.Text = input;
                            elseif #inp.KeyCode.Name == 1 or table.find(whitelistedBoxKeys, inp.KeyCode) or inp.KeyCode.Name == 'Space' or inp.KeyCode.Name == 'Minus' or inp.KeyCode.Name == 'Equals' or inp.KeyCode.Name == 'Backquote' then
                                local wlIdx = table.find(whitelistedBoxKeys, inp.KeyCode)
                                local keyString = inp.KeyCode.Name == 'Space' and ' ' or inp.KeyCode.Name == 'Minus' and '_' or inp.KeyCode.Name == 'Equals' and '+' or inp.KeyCode.Name == 'Backquote' and '~' or wlIdx ~= nil and tostring(wlIdx-1) or inp.KeyCode.Name
                                if not (inputservice:IsKeyDown(Enum.KeyCode.LeftShift) and not inputservice:IsKeyDown(Enum.KeyCode.RightShift)) then
                                    keyString = keyString:lower();
                                    if inp.KeyCode.Name == 'Minus' then
                                        keyString = '-'
                                    elseif inp.KeyCode.Name == 'Equals' then
                                        keyString = '='
                                    elseif inp.KeyCode.Name == 'Backquote' then
                                        keyString = '`'
                                    end
                                else
                                    if keyString == '1' then
                                        keyString = '!'
                                    elseif keyString == '2' then
                                        keyString = '@'
                                    elseif keyString == '3' then
                                        keyString = '#'
                                    elseif keyString == '4' then
                                        keyString = '$'
                                    elseif keyString == '5' then
                                        keyString = '%'
                                    elseif keyString == '6' then
                                        keyString = '^'
                                    elseif keyString == '7' then
                                        keyString = '&'
                                    elseif keyString == '8' then
                                        keyString = '*'
                                    elseif keyString == '9' then
                                        keyString = '('
                                    elseif keyString == '0' then
                                        keyString = ')'
                                    end
                                end
                                input = input..keyString;
                                self.objects.inputText.Text = input;
                            end
                        end)

                    end

                    function box:ReleaseFocus(apply)
                        box.focused = false;
                        self.objects.inputText.ThemeColor = 'Option Text 2';
                        if apply then
                            box:SetInput(input);
                        end
                        c:Disconnect();
                    end

                    tooltip(box);
                    box:SetText(box.text);
                    box:SetInput(box.input, true);
                    self:UpdateOptions();
                    return box
                end

                -- // Keybind
                function section:AddBind(data)
                    local bind = {
                        class = 'bind';
                        flag = data.flag;
                        text = '';
                        tooltip = '';
                        bind = 'none';
                        mode = 'toggle';
                        order = #self.options+1;
                        callback = function() end;
                        keycallback = function() end;
                        indicatorValue = library.keyIndicator:AddValue({value = 'value', key = 'key', enabled = false});
                        noindicator = false;
                        state = false;
                        nomouse = false;
                        enabled = true;
                        binding = false;
                        risky = false;
                        objects = {};
                    };

                    local blacklist = {'objects'};
                    for i,v in next, data do
                        if not table.find(blacklist, i) and bind[i] ~= nil then
                            bind[i] = v
                        end
                    end
                    
                    table.insert(self.options, bind)

                    if bind.flag then
                        library.options[bind.flag] = bind;
                    end

                    --- Create Objects ---
                    do
                        local objs = bind.objects;
                        local z = library.zindexOrder.window+25;

                        objs.holder = utility:Draw('Square', {
                            Size = newUDim2(1,0,0,19);
                            Transparency = 0;
                            ZIndex = z+5;
                            Parent = section.objects.optionholder;
                        })

                        objs.text = utility:Draw('Text', {
                            Position = newUDim2(0,2,0,2);
                            ThemeColor = bind.risky and 'Risky Text' or 'Option Text 2';
                            Size = 15;
                            Font = 2;
                            ZIndex = z+1;
                            Outline = true;
                            Parent = objs.holder;
                        })

                        objs.keyText = utility:Draw('Text', {
                            ThemeColor = 'Option Text 3';
                            Size = 15;
                            Font = 2;
                            ZIndex = z+1;
                            Parent = objs.holder;
                        })

                        utility:Connection(objs.holder.MouseEnter, function()
                            objs.keyText.ThemeColor = 'Accent';
                        end)

                        utility:Connection(objs.holder.MouseLeave, function()
                            objs.keyText.ThemeColor = bind.binding and 'Accent' or 'Option Text 3';
                        end)

                        utility:Connection(objs.holder.MouseButton1Down, function()
                            if not bind.binding then
                                bind:SetKeyText('...');
                                bind.binding = true;
                            end
                        end)

                    end
                    ----------------------

                    local c

                    function bind:SetText(str)
                        if typeof(str) == 'string' then
                            self.text = str;
                            self.objects.text.Text = str;
                            self.indicatorValue:SetKey(str);
                        end
                    end

                    function bind:SetBind(keybind)
                        if c then
                            c:Disconnect();
                            if bind.flag then
                                library.flags[bind.flag] = false;
                            end
                            bind.callback(false);
                        end
                        local keyName = 'NONE'
                        self.bind = (keybind and keybind) or keybind or self.bind
                        if self.bind == Enum.KeyCode.Backspace then
                            self.bind = 'none';
                        else
                            keyName = keyNames[keybind] or keybind.Name or keybind
                        end
                        self.keycallback(self.bind);
                        self:SetKeyText(keyName:upper());
                        self.indicatorValue:SetKey((self.text == nil or self.text == '') and (self.flag == nil and 'unknown' or self.flag) or self.text); -- this is so dumb
                        self.indicatorValue:SetValue('['..keyName:upper()..']');
                        self.objects.keyText.ThemeColor = self.objects.holder.Hover and 'Accent' or 'Option Text 3';
                    end

                    function bind:SetKeyText(str)
                        str = tostring(str);
                        self.objects.keyText.Text = '['..str..']';
                        self.objects.keyText.Position = newUDim2(1,-self.objects.keyText.TextBounds.X, 0, 2);
                    end

                    utility:Connection(inputservice.InputBegan, function(inp)
                        if inputservice:GetFocusedTextBox() then
                            return
                        elseif bind.binding then
                            local key = (table.find({Enum.UserInputType.MouseButton1, Enum.UserInputType.MouseButton2, Enum.UserInputType.MouseButton3}, inp.UserInputType) and not bind.nomouse) and inp.UserInputType
                            bind:SetBind(key or (not table.find(blacklistedKeys, inp.KeyCode)) and inp.KeyCode)
                            bind.binding = false
                        elseif not bind.binding and self.bind == 'none' then
                            bind.state = true
                            library.flags[bind.flag] = bind.state
                        elseif (inp.KeyCode == bind.bind or inp.UserInputType == bind.bind) and not bind.binding then
                            if bind.mode == 'toggle' then
                                bind.state = not bind.state
                                if bind.flag then
                                    library.flags[bind.flag] = bind.state;
                                end
                                bind.callback(bind.state)
                                bind.indicatorValue:SetEnabled(bind.state and not bind.noindicator);
                            elseif bind.mode == 'hold' then
                                if bind.flag then
                                    library.flags[bind.flag] = true;
                                end
                                bind.indicatorValue:SetEnabled(true and not bind.noindicator);
                                c = utility:Connection(runservice.RenderStepped, function()
                                    bind.callback(true);
                                end)
                            end
                        end
                    end)

                    utility:Connection(inputservice.InputEnded, function(inp)
                        if bind.bind ~= 'none' then
                            if inp.KeyCode == bind.bind or inp.UserInputType == bind.key then
                                if c then
                                    c:Disconnect();
                                    if bind.flag then
                                        library.flags[bind.flag] = false;
                                    end
                                    bind.callback(false);
                                    bind.indicatorValue:SetEnabled(false);
                                end
                            end
                        end
                    end)

                    tooltip(bind);
                    bind:SetBind(bind.bind);
                    bind:SetText(bind.text);
                    self:UpdateOptions();
                    return bind
                end

                -- // Dropdown
                function section:AddList(data)
                    local list = {
                        class = 'list';
                        flag = data.flag;
                        text = '';
                        selected = '';
                        tooltip = '';
                        order = #self.options+1;
                        callback = function() end;
                        enabled = true;
                        multi = false;
                        open = false;
                        risky = false;
                        values = {};
                        objects = {};
                    }

                    table.insert(self.options, list);

                    local blacklist = {'objects'};
                    for i,v in next, data do
                        if not table.find(blacklist, i) then
                            list[i] = v
                        end
                    end

                    if list.flag then
                        library.flags[list.flag] = list.selected;
                        library.options[list.flag] = list;
                    end

                    -- Create Objects --
                    do
                        local objs = list.objects;
                        local z = library.zindexOrder.window+25;

                        objs.holder = utility:Draw('Square', {
                            Size = newUDim2(1,0,0,40);
                            Transparency = 0;
                            ZIndex = z+4;
                            Parent = section.objects.optionholder;
                        })

                        objs.background = utility:Draw('Square', {
                            Size = newUDim2(1,-4,0,15);
                            Position = newUDim2(0,2,1,-19);
                            ThemeColor = 'Option Background';
                            ZIndex = z+2;
                            Parent = objs.holder;
                        })

                        objs.border1 = utility:Draw('Square', {
                            Size = newUDim2(1,2,1,2);
                            Position = newUDim2(0,-1,0,-1);
                            ThemeColor = 'Option Border 1';
                            ZIndex = z+1;
                            Parent = objs.background;
                        })

                        objs.border2 = utility:Draw('Square', {
                            Size = newUDim2(1,2,1,2);
                            Position = newUDim2(0,-1,0,-1);
                            ThemeColor = 'Option Border 2';
                            ZIndex = z;
                            Parent = objs.border1;
                        })

                        objs.gradient = utility:Draw('Image', {
                            Size = newUDim2(1,0,1,0);
                            Data = library.images.gradientp90;
                            Transparency = .65;
                            ZIndex = z+4;
                            Parent = objs.background;
                        })

                        objs.text = utility:Draw('Text', {
                            Position = newUDim2(0,2,0,2);
                            ThemeColor = list.risky and 'Risky Text Enabled' or 'Option Text 2';
                            Size = 15;
                            Font = 2;
                            ZIndex = z+1;
                            Outline = true;
                            Parent = objs.holder;
                        })

                        objs.inputText = utility:Draw('Text', {
                            Position = newUDim2(0,4,0,0);
                            ThemeColor = 'Option Text 2';
                            Text = 'none',
                            Size = 15;
                            Font = 2;
                            ZIndex = z+5;
                            Outline = true;
                            Parent = objs.background;
                        })

                        objs.openText = utility:Draw('Text', {
                            Position = newUDim2(1,-10,0,0);
                            ThemeColor = 'Option Text 3';
                            Text = '+';
                            Size = 15;
                            Font = 2;
                            ZIndex = z+5;
                            Outline = true;
                            Parent = objs.background;
                        })

                        utility:Connection(objs.holder.MouseEnter, function()
                            objs.border1.ThemeColor = 'Accent';
                        end)

                        utility:Connection(objs.holder.MouseLeave, function()
                            objs.border1.ThemeColor = 'Option Border 1';
                        end)

                        utility:Connection(objs.holder.MouseButton1Down, function()
                            if list.open then
                                list.open = false;
                                objs.openText.Text = '+';
                                if window.dropdown.selected == list then
                                    window.dropdown.selected = nil;
                                    window.dropdown.objects.background.Visible = false;
                                end
                            else
                                if window.dropdown.selected ~= nil then
                                    window.dropdown.selected.open = false
                                end
                                list.open = true;
                                objs.openText.Text = '-';
                                window.dropdown.selected = list;
                                window.dropdown.objects.background.Visible = true;
                                window.dropdown.objects.background.Parent = objs.holder;
                                window.dropdown:Refresh();
                            end
                        end)


                    end
                    --------------------

                    function list:SetText(str)
                        if typeof(str) == 'string' then
                            self.text = str;
                            self.objects.text.Text = str;
                        end
                    end

                    function list:Select(option, nocallback)
                        option = typeof(option) == 'table' and (self.multi == true and option or (#option == 0 and nil or option[1])) or self.multi == true and {option} or option;
                        if option ~= nil then
                            self.selected = option;
                            local text = typeof(option) == 'table' and (#option == 0 and "none" or table.concat(option, ', ')) or tostring(option);
                            local label = self.objects.inputText
                            label.Text = text;
                            if label.TextBounds.X > self.objects.background.Object.Size.X - 10 then
                                local split = text:split('');
                                for i = 1,#split do
                                    label.Text = table.concat(split, '', 1, i)
                                    if label.TextBounds.X > self.objects.background.Object.Size.X - 10 then
                                        label.Text = label.Text:sub(1,-6)..'...';
                                        break
                                    end
                                end
                            end
                            if self.flag then
                                library.flags[self.flag] = self.selected
                            end
                            if not nocallback then
                                self.callback(self.selected);
                            end
                        end
                    end

                    function list:AddValue(value)
                        table.insert(list.values, tostring(value));
                        if window.dropdown.selected == list then
                            window.dropdown:Refresh()
                        end
                    end

                    function list:RemoveValue(value)
                        if table.find(list.values, value) then
                            table.remove(list.values, table.find(list.values, value));
                            if window.dropdown.selected == list then
                                window.dropdown:Refresh()
                            end
                        end
                    end

                    function list:ClearValues()
                        table.clear(list.values);
                        if window.dropdown.selected == list then
                            window.dropdown:Refresh()
                        end
                    end

                    tooltip(list);
                    list:Select((data.value or data.selected) or (list.multi and 'none' or list.values[1]), true);
                    list:SetText(list.text);
                    self:UpdateOptions();
                    return list
                end

                -- Text
                function section:AddText(data)
                    local text = {
                        class = 'text';
                        flag = data.flag;
                        text = '';
                        tooltip = '';
                        order = #self.options+1;
                        enabled = true;
                        risky = false;
                        objects = {};
                    };

                    local blacklist = {'objects'};
                    for i,v in next, data do
                        if not table.find(blacklist, i) and text[i] ~= nil then
                            text[i] = v
                        end
                    end

                    if data.flag then
                        library.options[data.flag] = text;
                    end

                    table.insert(self.options, text)

                    --- Create Objects ---
                    do
                        local objs = text.objects;
                        local z = library.zindexOrder.window+25;

                        objs.holder = utility:Draw('Square', {
                            Transparency = 0;
                            ZIndex = z+5;
                            Parent = section.objects.optionholder;
                        })

                        objs.text = utility:Draw('Text', {
                            Position = newUDim2(0,2,0,2);
                            ThemeColor = text.risky and 'Risky Text Enabled' or 'Option Text 2';
                            Size = 15;
                            Font = 2;
                            ZIndex = z+1;
                            Outline = true;
                            Parent = objs.holder;
                        })
                    end
                    ----------------------

                    function text:SetText(str)
                        if typeof(str) == 'string' then
                            self.text = str;
                            self.objects.text.Text = str;
                            self.objects.holder.Size = newUDim2(1,0,0,self.objects.text.TextBounds.Y + 6);
                            section:UpdateOptions();
                        end
                    end

                    text:SetText(text.text);
                    self:UpdateOptions();
                    return text
                end

                -----------------------

                section:UpdateOptions();
                section:SetText(section.text);
                self:UpdateSections();
                return section;
            end

            function tab:UpdateSections()
                table.sort(self.sections, function(a,b) return a.order < b.order end)
                local heights = {0, 0}
                local padding = 15
                for _, section in ipairs(self.sections) do
                    if section.objects.background.Visible ~= (section.enabled and tab.selected) then
                        section.objects.background.Visible = section.enabled and tab.selected
                        section:UpdateOptions()
                    end
                    if section.enabled then
                        local side = section.side
                        if heights[side] > 0 then heights[side] += padding end
                        heights[side] += section.objects.background.AbsoluteSize.Y
                    end
                end
                local viewportHeight = window.objects.columnholder1.AbsoluteSize.Y
                self.maxScroll = math.max(0, math.max(heights[1], heights[2]) - viewportHeight + 2)
                self.scrollOffset = math.clamp(self.scrollOffset or 0, 0, self.maxScroll)
                local y = {0, 0}
                for _, section in ipairs(self.sections) do
                    if section.enabled then
                        local side = section.side
                        section.objects.background.Position = newUDim2(0, 0, 0, y[side] - self.scrollOffset)
                        y[side] += section.objects.background.AbsoluteSize.Y + padding
                    end
                    section:SetText(section.text)
                end
            end

            function tab:Scroll(delta)
                if not self.selected or self.maxScroll <= 0 then return end
                self.scrollOffset = math.clamp(self.scrollOffset + delta, 0, self.maxScroll)
                if window.colorpicker.selected then window.colorpicker.selected:SetOpen(false) end
                self:UpdateSections()
            end

            function tab:SetText(str)
                if typeof(str) == 'string' then
                    self.text = str;
                    self.objects.text.Text = str;
                    window:UpdateTabs();
                end
            end

            function tab:Select()
                if window.CloseAdvanced then window:CloseAdvanced() end
                if window.colorpicker.selected then
                    window.colorpicker.selected:SetOpen(false)
                end
                window.selectedTab = tab;
                window:UpdateTabs();
                for i,v in next, window.tabs do
                    if v.callback then
                        v.callback(v == tab)
                    end
                end
            end

            if window.selectedTab == nil then
                tab:Select();
            end

            tab:SetText(tab.text);
            window:UpdateTabs();
            return tab;
        end

        function window:UpdateTabs()
            table.sort(self.tabs, function(a,b)
                return a.order < b.order
            end)
            -- Keep every tab reachable on short mobile / landscape viewports.
            local compact = self.objects.sidebar.AbsoluteSize.Y < 300
            local top = compact and 54 or 64
            self.objects.tabHolder.Position = newUDim2(0, 6, 0, top)
            self.objects.tabHolder.Size = newUDim2(1, -12, 1, -top - 2)
            self.objects.sidebarDivider.Position = newUDim2(0, 10, 0, top - 7)
            local gap = compact and 2 or 4
            local rowHeight = math.min(29, math.max(16,
                (self.objects.tabHolder.AbsoluteSize.Y - math.max(0, #self.tabs - 1) * gap) / math.max(1, #self.tabs)))
            local pos = 0;
            for i,v in next, self.tabs do
                local objs = v.objects;
                v.selected = v == self.selectedTab;
                objs.background.ThemeColor = v.selected and 'Selected Tab Background' or 'Unselected Tab Background';
                objs.background.Size = newUDim2(1, 0, 0, rowHeight);
                objs.background.Position = newUDim2(0, 0, 0, pos)

                objs.text.ThemeColor = v.selected and 'Selected Tab Text' or 'Unselected Tab Text';
                objs.text.Center = false
                objs.text.Position = newUDim2(0, 10, 0, math.max(1, math.floor((rowHeight - 15) / 2)) );

                objs.topBorder.ThemeColor = v.selected and 'Accent' or 'Unselected Tab Background';
                objs.topBorder.Size = newUDim2(0, 2, 1, -10);
                objs.topBorder.Position = newUDim2(0, 0, 0, 5);

                pos += rowHeight + gap

                v:UpdateSections();

            end
        end

        window:SetOpen(true);
        return window;
    end

    -- Tooltip
    do
        local z = library.zindexOrder.window + 2000;
        tooltipObjects.background = utility:Draw('Square', {
            ThemeColor = 'Group Background';
            ZIndex = z;
            Visible = false;
        })

        tooltipObjects.border1 = utility:Draw('Square', {
            Size = UDim2.new(1,2,1,2);
            Position = UDim2.new(0,-1,0,-1);
            ThemeColor = 'Border 1';
            ZIndex = z-1;
            Parent = tooltipObjects.background;
        })

        tooltipObjects.border2 = utility:Draw('Square', {
            Size = UDim2.new(1,4,1,4);
            Position = UDim2.new(0,-2,0,-2);
            ThemeColor = 'Border 3';
            ZIndex = z-2;
            Parent = tooltipObjects.background;
        })

        tooltipObjects.text = utility:Draw('Text', {
            Position = UDim2.new(0,3,0,0);
            ThemeColor = 'Primary Text';
            Size = 13;
            Font = 2;
            ZIndex = z+1;
            Outline = true;
            Parent = tooltipObjects.background;
        })

        tooltipObjects.riskytext = utility:Draw('Text', {
            Position = UDim2.new(0,3,0,0);
            ThemeColor = 'Risky Text Enabled';
            Text = '[RISKY]';
            Size = 13;
            Font = 2;
            ZIndex = z+1;
            Outline = true;
            Parent = tooltipObjects.background;
        })

    end
    
    -- Watermark
    do
        if not IonHub_User then
            getgenv().IonHub_User = {
                UID = 0, 
                User = "admin"
            }
        end
        self.watermark = {
            objects = {};
            text = {
                {self.cheatname, true},
                {"Private", true},
                {self.gamename, true},
                {'0 fps', true},
                {'0ms', true},
                {'00:00:00', true},
                {'M, D, Y', true},
            };
            lock = 'custom';
            position = newUDim2(0,0,0,0);
            refreshrate = 25;
        }

        function self.watermark:Update()
            self.objects.background.Visible = library.flags.watermark_enabled
            if library.flags.watermark_enabled then
                local date = {os.date('%b',os.time()), os.date('%d',os.time()), os.date('%Y',os.time())}
                local daySuffix = math.floor(date[2]%10)
                date[2] = date[2]..(daySuffix == 1 and 'st' or daySuffix == 2 and 'nd' or daySuffix == 3 and 'rd' or 'th')

                self.text[4][1] = library.stats.fps..' fps'
                self.text[5][1] = floor(library.stats.ping)..'ms'
                self.text[6][1] = os.date('%X', os.time())
                self.text[7][1] = table.concat(date, ', ')

                local text = {};
                for _,v in next, self.text do
                    if v[2] then
                        table.insert(text, v[1]);
                    end
                end

                self.objects.text.Text = table.concat(text,' | ')
                self.objects.background.Size = newUDim2(0, self.objects.text.TextBounds.X + 10, 0, 17)

                local size = self.objects.background.Object.Size;
                local screensize = workspace.CurrentCamera.ViewportSize;

                self.position = (
                    self.lock == 'Top Right' and newUDim2(0, screensize.X - size.X - 15, 0, 15) or
                    self.lock == 'Top Left' and newUDim2(0, 15, 0, 15) or
                    self.lock == 'Bottom Right' and newUDim2(0, screensize.X - size.X - 15, 0, screensize.Y - size.Y - 15) or
                    self.lock == 'Bottom Left' and newUDim2(0, 15, 0, screensize.Y - size.Y - 15) or
                    self.lock == 'Top' and newUDim2(0, screensize.X / 2 - size.X / 2, 0, 15) or
                    newUDim2(library.flags.watermark_x / 100, 0, library.flags.watermark_y / 100, 0)
                )

                self.objects.background.Position = self.position
            end
        end

        do
            local objs = self.watermark.objects;
            local z = self.zindexOrder.watermark;
            
            objs.background = utility:Draw('Square', {
                Visible = false;
                Size = newUDim2(0, 200, 0, 17);
                Position = newUDim2(0,800,0,100);
                ThemeColor = 'Background';
                ZIndex = z;
            })

            objs.border1 = utility:Draw('Square', {
                Size = newUDim2(1,2,1,2);
                Position = newUDim2(0,-1,0,-1);
                ThemeColor = 'Border 2';
                Parent = objs.background;
                ZIndex = z-1;
            })

            objs.border2 = utility:Draw('Square', {
                Size = newUDim2(1,2,1,2);
                Position = newUDim2(0,-1,0,-1);
                ThemeColor = 'Border 3';
                Parent = objs.border1;
                ZIndex = z-2;
            })
            
            objs.topbar = utility:Draw('Square', {
                Size = newUDim2(1,0,0,1);
                ThemeColor = 'Accent';
                ZIndex = z+1;
                Parent = objs.background;
            })

            objs.text = utility:Draw('Text', {
                Position = newUDim2(.5,0,0,2);
                ThemeColor = 'Primary Text';
                Text = 'Watermark Text';
                Size = 13;
                Font = 2;
                ZIndex = z+1;
                Outline = true;
                Center = true;
                Parent = objs.background;
            })

        end
    end

    local lasttick = tick();
    utility:Connection(runservice.RenderStepped, function(step)
        library.stats.fps = floor(1/step)
        library.stats.ping = stats.Network.ServerStatsItem["Data Ping"]:GetValue()
        library.stats.sendkbps = stats.DataSendKbps
        library.stats.receivekbps = stats.DataReceiveKbps

        if (tick()-lasttick)*1000 > library.watermark.refreshrate then
            lasttick = tick()
            library.watermark:Update()
        end
    end)

    self.keyIndicator = self.NewIndicator({title = 'Keybinds', pos = newUDim2(0,15,0,325), enabled = true});
    
    self.targetIndicator = self.NewIndicator({title = 'Target Info', pos = newUDim2(0,15,0,350), enabled = false});
    self.targetName = self.targetIndicator:AddValue({key = 'Name     :', value = 'nil'})
    self.targetDisplay = self.targetIndicator:AddValue({key = 'DName    :', value = 'nil'})
    self.targetHealth = self.targetIndicator:AddValue({key = 'Health   :', value = '0'})
    self.targetDistance = self.targetIndicator:AddValue({key = 'Distance :', value = '0m'})
    self.targetTool = self.targetIndicator:AddValue({key = 'Weapon   :', value = 'nil'})

    self:SetTheme(library.theme);
    self:SetOpen(true);
    self.hasInit = true

end

function library:CreateSettingsTab(menu)
    local settingsTab = menu:AddTab('  Settings  ', 999);
    local configSection = settingsTab:AddSection('Config', 1);
    local mainSection = settingsTab:AddSection('Main', 1);

    configSection:AddBox({text = 'Config Name', flag = 'configinput'})
    configSection:AddList({text = 'Config', flag = 'selectedconfig'})

    local function refreshConfigs()
        library.options.selectedconfig:ClearValues();
        for _,v in next, listfiles(self.cheatname..'/'..self.gamename..'/configs') do
            local ext = '.'..v:split('.')[#v:split('.')];
            if ext == self.fileext then
                library.options.selectedconfig:AddValue(v:split('\\')[#v:split('\\')]:sub(1,-#ext-1))
            end
        end
    end

    configSection:AddButton({text = 'Load', confirm = true, callback = function()
        library:LoadConfig(library.flags.selectedconfig);
    end}):AddButton({text = 'Save', confirm = true, callback = function()
        library:SaveConfig(library.flags.selectedconfig);
    end})

    configSection:AddButton({text = 'Create', confirm = true, callback = function()
        if library:GetConfig(library.flags.configinput) then
            library:SendNotification('Config \''..library.flags.configinput..'\' already exists.', 5, c3new(1,0,0));
            return
        end
        writefile(self.cheatname..'/'..self.gamename..'/configs/'..library.flags.configinput.. self.fileext, http:JSONEncode({}));
        refreshConfigs()
    end}):AddButton({text = 'Delete', confirm = true, callback = function()
        if library:GetConfig(library.flags.selectedconfig) then
            delfile(self.cheatname..'/'..self.gamename..'/configs/'..library.flags.selectedconfig.. self.fileext);
            refreshConfigs()
        end
    end})

    refreshConfigs()

    mainSection:AddBind({text = 'Open / Close', flag = 'togglebind', nomouse = true, noindicator = true, bind = Enum.KeyCode.End, callback = function()
        library:SetOpen(not library.open)
    end});

    mainSection:AddButton({text = 'Join Discord', flag = 'joindiscord', confirm = true, callback = function()
        local res = syn.request({
            Url = 'https://discord.gg/rkRW5VrbWu',
            Method = 'POST',
            Headers = {
                ['Content-Type'] = 'application/json',
                Origin = 'https://discord.com'
            },
            Body = game:GetService('HttpService'):JSONEncode({
                cmd = 'INVITE_BROWSER',
                nonce = game:GetService('HttpService'):GenerateGUID(false),
                args = {code = 'rkRW5VrbWu'}
            })
        })
        if res.Success then
            library:SendNotification(library.cheatname..' | Joined Discord', 3);
        end
    end})

    mainSection:AddButton({text = 'Rejoin Server', confirm = true, callback = function()
        game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, game.JobId);
    end})

    mainSection:AddButton({text = 'Rejoin Game', confirm = true, callback = function()
        game:GetService("TeleportService"):Teleport(game.PlaceId);
    end})

    mainSection:AddButton({text = 'Copy Join Script', callback = function()
        setclipboard(([[game:GetService("TeleportService"):TeleportToPlaceInstance(%s, "%s")]]):format(game.PlaceId, game.JobId))
    end})

    mainSection:AddButton({text = "Unload", confirm = true,
       callback = function(bool)
           if bool then
               library:Unload() 
           else
               library:Unload() 
           end
       end})

    mainSection:AddSeparator({text = 'Indicators'});

    mainSection:AddToggle({text = 'Watermark', flag = 'watermark_enabled', state = true,});

    mainSection:AddSlider({text = 'Custom X', flag = 'watermark_x', suffix = '%', min = 0, max = 100, increment = .1, value = 6});
    mainSection:AddSlider({text = 'Custom Y', flag = 'watermark_y', suffix = '%', min = 0, max = 100, increment = .1, value = 1});

    mainSection:AddToggle({text = 'Keybinds', flag = 'keybind_indicator', state = true, callback = function(bool)
        library.keyIndicator:SetEnabled(bool);
    end})
    mainSection:AddSlider({text = 'Position X', flag = 'keybind_indicator_x', min = 0, max = 100, increment = .1, value = .5, callback = function()
        library.keyIndicator:SetPosition(newUDim2(library.flags.keybind_indicator_x / 100, 0, library.flags.keybind_indicator_y / 100, 0));    
    end});
    mainSection:AddSlider({text = 'Position Y', flag = 'keybind_indicator_y', min = 0, max = 100, increment = .1, value = 30, callback = function()
        library.keyIndicator:SetPosition(newUDim2(library.flags.keybind_indicator_x / 100, 0, library.flags.keybind_indicator_y / 100, 0));    
    end});



    local themeStrings = {"Custom"};
    for _,v in next, library.themes do
        table.insert(themeStrings, v.name)
    end
    local themeSection = settingsTab:AddSection('Custom Theme', 2);
    local setByPreset = false
themeSection:AddList({text = 'Presets', flag = 'preset_theme', values = themeStrings, callback = function(newTheme)
        if newTheme == "Custom" then return end
        setByPreset = true
        for _,v in next, library.themes do
            if v.name == newTheme then
                for x, d in pairs(library.options) do
                    if v.theme[tostring(x)] ~= nil then
                        d:SetColor(v.theme[tostring(x)])
                    end
                end
                library:SetTheme(v.theme)
                break
            end
        end
        setByPreset = false
    end}):Select('Default');

    for i, v in pairs(library.theme) do
        themeSection:AddColor({text = i, flag = i, color = library.theme[i], callback = function(c3)
            library.theme[i] = c3
            library:SetTheme(library.theme)
            if not setByPreset and not setByConfig then 
                library.options.preset_theme:Select('Custom')
            end
        end});
    end

    return settingsTab;
end

return library
end
local Tokyo
local uiOk, uiErr = pcall(function()
    assert(Drawing and type(Drawing.new) == "function", "Tokyo requires Drawing.new")
    Tokyo = createTokyo()
    for key, value in pairs(Tokyo.themes[1].theme) do Tokyo.theme[key] = value end
    -- Dada: charcoal surfaces, muted sea-glass accent, fine panel outlines.
    local palette = {
        ["Accent"] = Color3.fromRGB(132, 190, 184),
        ["Background"] = Color3.fromRGB(12, 15, 16),
        ["Group Background"] = Color3.fromRGB(15, 18, 19),
        ["Section Background"] = Color3.fromRGB(18, 22, 23),
        ["Selected Tab Background"] = Color3.fromRGB(28, 43, 42),
        ["Unselected Tab Background"] = Color3.fromRGB(12, 15, 16),
        ["Selected Tab Text"] = Color3.fromRGB(220, 242, 239),
        ["Unselected Tab Text"] = Color3.fromRGB(161, 174, 173),
        ["Primary Text"] = Color3.fromRGB(218, 231, 229),
        ["Option Text 1"] = Color3.fromRGB(230, 237, 236),
        ["Option Text 2"] = Color3.fromRGB(199, 211, 209),
        ["Option Text 3"] = Color3.fromRGB(157, 173, 170),
        ["Option Background"] = Color3.fromRGB(27, 34, 35),
        ["Option Border 1"] = Color3.fromRGB(65, 82, 80),
        ["Border 1"] = Color3.fromRGB(49, 63, 62),
        ["Border 2"] = Color3.fromRGB(12, 15, 16),
        ["Border 3"] = Color3.fromRGB(7, 9, 10),
    }
    for key, value in pairs(palette) do Tokyo.theme[key] = value end
    Tokyo.toggleKey = Enum.KeyCode.RightShift
    Tokyo:init()
    Tokyo.keyIndicator:SetEnabled(false)
end)
if not uiOk then
    if Tokyo then pcall(function() Tokyo:Unload() end) end
    warn("DaDa Tokyo: menu initialization failed: " .. tostring(uiErr))
    return
end

-- This guard also prevents duplicating the original script's hooks and loops.
env.DaDaStarted = true
local Library = {}
function Library:Notify(info)
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = info.Title or "DaDa", Text = info.Description or "", Duration = info.Time or 3
        })
    end)
end
--[[
	WARNING: Heads up! This script has not been verified by ScriptBlox. Use at your own risk!
]]
-- DaDa | Prison Life
-- Original gameplay implementation: Kayen Hub; mobile UI: DaDa

local Players = game:GetService("Players")
local player = Players.LocalPlayer
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local HttpService = game:GetService("HttpService")

local player = Players.LocalPlayer
while not player do task.wait() player = Players.LocalPlayer end
local playerGui = player:WaitForChild("PlayerGui")
local camera = workspace.CurrentCamera
local defaultCameraFOV = camera.FieldOfView
local mouse = player:GetMouse()

-- ============ SETTINGS ============
getgenv().SilentAimSettings = {
    Enabled = false,
    ForceFieldCheck = true,
    TargetPart = "HumanoidRootPart",
    Method = "Raycast",
    VisibleCheck = true,
    TeamCheck = true,
    Smoothing = 0,
    PredictionEnabled = true,
    PredictionStrength = 1,
    HitChance = 100,
    FOVEnabled = true,
    FOVRadius = 100,
    FOVColor = Color3.fromRGB(255, 255, 255),
    FOVThickness = 1,
    FriendCheck = true,
    SpinbotSpeed = 0,
    ESPEnabled = false,
    ESPNamesEnabled = true,
    ESPOutlineEnabled = false,
    ESPChamsEnabled = false,
    ESPRoleColors = {
        Inmates = Color3.fromRGB(255, 153, 0),
        Guards = Color3.fromRGB(0, 115, 255),
        Criminals = Color3.fromRGB(255, 60, 60),
        Neutral = Color3.fromRGB(255, 255, 255),
    },
    ESPTargetColor = Color3.fromRGB(255, 182, 255),
    ESPNameUseRoleColor = true, ESPNameColor = Color3.fromRGB(255, 255, 255),
    ESPTracerUseRoleColor = true, ESPTracerColor = Color3.fromRGB(255, 255, 255),
    ESPOutlineUseRoleColor = true, ESPOutlineColor = Color3.fromRGB(255, 255, 255),
    ESPChamsUseRoleColor = true, ESPChamsColor = Color3.fromRGB(255, 255, 255),
    TargetTeams = { Inmates = true, Guards = true, Criminals = true },
    HostileCheck = false,
    TrespassCheck = false,
    TracerColor = Color3.fromRGB(255, 182, 255),
    TracerThickness = 1.5, -- Drawing thickness in pixels
    TracerESPEnabled = false,
    ESPBoxesEnabled = false,
    ESPBoxFillEnabled = false,
    DamageGhostEnabled = false,
    DamageGhostDuration = 1.2,
    DamageGhostColor = Color3.fromRGB(0, 200, 255),
    WorldFogEnabled = false,
    WorldFogColor = Color3.fromRGB(180, 190, 205),
    WorldFogDistance = 250,
    WorldExposureEnabled = false,
    WorldExposure = 0,
    ESPBoxStyle = "Full",
    ESPBoxUseRoleColor = true,
    ESPBoxColor = Color3.fromRGB(255, 255, 255),
    ESPHealthEnabled = false,
    ESPToolEnabled = false,
    TracerTargetOnly = false,
    Autoshoot = false,
    AutoArrestEnabled = false,
    SilentAimRange = 500,
    CameraFOVEnabled = false, 
    CameraFOV = 70,
    NoclipEnabled = false,
    InfiniteJumpEnabled = false,
    CFrameSpeedEnabled = false,
    CFrameSpeed = 16, -- Extra studs per second on top of normal movement.
    CFrameJumpEnabled = false,
    CFrameJumpBoost = 35, -- Extra upward speed during a short CFrame boost.
    InvisibleEnabled = false,
    AntiInvisibleEnabled = false,
    TargetOnPlayer = {},
    IgnoreTargets = {},
    AimMode = "FOV",
    GunModEnabled = false,
    AutoFire = false,
    FastFirerateEnabled = false,
    FireRateValue = 0.01,
    AutoReloadEnabled = false,
    KillEffectEnabled = false,
    KillEffectColor = Color3.fromRGB(255, 255, 255),
    KillEffectFadeDuration = 0.25,
    KillLogsEnabled = false,
    HitLogsEnabled = false,
    HitboxExpanderEnabled = false,
    HitboxTeamCheck = true,
    GetWeaponsList = {},
    AutoGetWeapons = false,
    InfiniteStamina = false,
    HitboxSize = 1,
    HitboxTransparency = 0.5,
    HitboxShape = "Box",
    GunSwitchList = {},
    GunSwitchDelay = 0.01,
    GunSwitchEnabled = false,
    GunSwitchCycleAll = false,
    AntiSitEnabled = false,
    ESPTextColor = Color3.fromRGB(255, 255, 255),
    ESPTargetTextColor = Color3.fromRGB(255, 182, 255),
    ESPTargetNameEnabled = false,
    TargetCustomText = "Target",
    ESPNameTextSize = 10,
    ESPTargetNameTextSize = 12,
}

local Settings = getgenv().SilentAimSettings
local currentSkybox = nil
local smoothedTargetPosition = nil
local currentTarget = nil
local lastTargetPlayer = nil
local shootRemote = nil
local AutoShootRaycastInProgress = false

-- ============ WORLD VISUALS (client only) ============
-- Save the game's values on enable and restore them on disable. Re-apply while
-- enabled when the game changes Lighting, without writing every frame.
do
    local applyingFog, applyingExposure = false, false
    local fogBefore, exposureBefore
    local savedAtmospheres = {}
    local function stashAtmosphere(atmosphere)
        if not atmosphere:IsA("Atmosphere") or savedAtmospheres[atmosphere] then return end
        savedAtmospheres[atmosphere] = atmosphere.Parent
        atmosphere.Parent = nil -- Roblox legacy Fog is ignored while an Atmosphere exists.
    end
    local function applyFog()
        if applyingFog or not Settings.WorldFogEnabled then return end
        applyingFog = true
        Lighting.FogColor = Settings.WorldFogColor
        Lighting.FogStart = 0
        Lighting.FogEnd = math.max(1, Settings.WorldFogDistance)
        applyingFog = false
    end
    local function applyExposure()
        if applyingExposure or not Settings.WorldExposureEnabled then return end
        applyingExposure = true
        Lighting.ExposureCompensation = Settings.WorldExposure
        applyingExposure = false
    end
    env.SetWorldFogEnabled = function(enabled)
        enabled = enabled == true
        if enabled == Settings.WorldFogEnabled then return end
        if enabled then
            fogBefore = {Color = Lighting.FogColor, Start = Lighting.FogStart, End = Lighting.FogEnd}
            Settings.WorldFogEnabled = true
            for _, child in ipairs(Lighting:GetChildren()) do stashAtmosphere(child) end
            applyFog()
        else
            Settings.WorldFogEnabled = false
            if fogBefore then
                Lighting.FogColor, Lighting.FogStart, Lighting.FogEnd = fogBefore.Color, fogBefore.Start, fogBefore.End
                fogBefore = nil
            end
            for atmosphere, parent in pairs(savedAtmospheres) do
                pcall(function() if atmosphere.Parent == nil and parent then atmosphere.Parent = parent end end)
            end
            table.clear(savedAtmospheres)
        end
    end
    env.SetWorldFogDistance = function(value)
        Settings.WorldFogDistance = value
        applyFog()
    end
    env.SetWorldExposureEnabled = function(enabled)
        enabled = enabled == true
        if enabled == Settings.WorldExposureEnabled then return end
        if enabled then
            exposureBefore = Lighting.ExposureCompensation
            Settings.WorldExposureEnabled = true
            applyExposure()
        else
            Settings.WorldExposureEnabled = false
            if exposureBefore ~= nil then Lighting.ExposureCompensation = exposureBefore; exposureBefore = nil end
        end
    end
    env.SetWorldExposure = function(value)
        Settings.WorldExposure = value
        applyExposure()
    end
    env.SetWorldFogColor = function(color)
        Settings.WorldFogColor = color
        applyFog()
    end
    for _, property in ipairs({"FogColor", "FogStart", "FogEnd"}) do
        Lighting:GetPropertyChangedSignal(property):Connect(applyFog)
    end
    Lighting:GetPropertyChangedSignal("ExposureCompensation"):Connect(applyExposure)
    Lighting.ChildAdded:Connect(function(child)
        if Settings.WorldFogEnabled and child:IsA("Atmosphere") then stashAtmosphere(child) end
    end)
end

-- ============ FOV ============
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "FOVGui"
screenGui.ResetOnSpawn = false
screenGui.Parent = playerGui

local fovCircle = Instance.new("Frame", screenGui)
fovCircle.Size = UDim2.new(0, Settings.FOVRadius * 2, 0, Settings.FOVRadius * 2)
fovCircle.AnchorPoint = Vector2.new(0.5, 0.5)
fovCircle.Position = UDim2.new(0.5, 0, 0.5, 0)
fovCircle.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
fovCircle.BackgroundTransparency = 1
fovCircle.BorderSizePixel = 0
Instance.new("UICorner", fovCircle).CornerRadius = UDim.new(1, 0)
Instance.new("UIStroke", fovCircle).Color = Settings.FOVColor
fovCircle.UIStroke.Thickness = Settings.FOVThickness
fovCircle.Visible = Settings.Enabled and Settings.FOVEnabled

function toggleFOVCircle(hide)
    local stroke = fovCircle:FindFirstChild("UIStroke")
    if stroke then
        stroke.Enabled = not hide
    end
end

-- ============ FORCEFIELD CHECK ============
function toggleForceFieldCheck(enabled)
    Settings.ForceFieldCheck = enabled
end

-- ============ 2D DRAWING ESP ============
-- All ESP features use the player's current role and its configurable color.
local function getESPRoleColor(plr)
    local role = plr.Team and plr.Team.Name or "Neutral"
    return Settings.ESPRoleColors[role] or Settings.ESPRoleColors.Neutral
end

local function getCurrentTargetPlayer()
    if Settings.Enabled and currentTarget and currentTarget.Parent then
        local targetChar = currentTarget.Parent
        if targetChar:IsA("Model") then
            return Players:GetPlayerFromCharacter(targetChar)
        end
    end
    return nil
end

local updateDrawingESP, removeDrawingESP
do
    local objects = {}
    local drawingAvailable = type(Drawing) == "table" and type(Drawing.new) == "function"
    local warnedDrawing = false
    local signs = {-1, 1}
    local iconGui = Instance.new("ScreenGui")
    iconGui.Name = "DaDaESPItems"
    iconGui.IgnoreGuiInset = true
    iconGui.ResetOnSpawn = false
    iconGui.DisplayOrder = 10
    iconGui.Parent = playerGui

    local function warnDrawing()
        if warnedDrawing then return end
        warnedDrawing = true
        warn("DaDa ESP: this environment does not support Drawing.new.")
        Library:Notify({Title = "DaDa ESP", Description = "Drawing.new is not supported by this executor", Time = 5})
    end

    local function newDrawing(kind)
        if not drawingAvailable then return nil end
        local ok, result = pcall(Drawing.new, kind)
        if not ok or not result then
            drawingAvailable = false
            warnDrawing()
            return nil
        end
        result.Visible = false
        result.Transparency = 1
        return result
    end

    local function hide(data)
        for _, object in ipairs(data.drawings) do object.Visible = false end
        data.icon.Visible = false
        data.text.Visible = false
    end

    local function getData(plr, needDrawings)
        local data = objects[plr]
        if not data then
            local icon = Instance.new("ImageLabel")
            icon.Name = "ItemIcon_" .. plr.UserId
            icon.BackgroundTransparency = 1
            icon.Size = UDim2.fromOffset(28, 28)
            icon.Visible = false
            icon.Parent = iconGui

            local text = Instance.new("TextLabel")
            text.Name = "ItemName_" .. plr.UserId
            text.BackgroundTransparency = 1
            text.Size = UDim2.fromOffset(180, 20)
            text.TextColor3 = Color3.fromRGB(255, 255, 255)
            text.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
            text.TextStrokeTransparency = 0
            text.Font = Enum.Font.GothamBold
            text.TextSize = 13
            text.Visible = false
            text.Parent = iconGui

            data = {drawings = {}, icon = icon, text = text, drawingAttempted = false}
            objects[plr] = data
        end
        if needDrawings and not data.drawingAttempted then
            data.drawingAttempted = true
            if not drawingAvailable then
                warnDrawing()
            else
                data.tracer = newDrawing("Line")
                data.fill = newDrawing("Square")
                data.outline = newDrawing("Square")
                data.box = newDrawing("Square")
                data.healthBack = newDrawing("Line")
                data.health = newDrawing("Line")
                for _, object in pairs({data.tracer, data.fill, data.outline, data.box, data.healthBack, data.health}) do
                    table.insert(data.drawings, object)
                end
                if data.fill then
                    data.fill.Filled = true
                    data.fill.Transparency = 0.25 -- Drawing: 0 is transparent, 1 is opaque.
                    pcall(function() data.fill.ZIndex = 0 end)
                end
                if data.outline then
                    data.outline.Filled = false
                    pcall(function() data.outline.ZIndex = 2 end)
                end
                if data.box then pcall(function() data.box.ZIndex = 3 end) end
                if data.box then data.box.Filled = false end
                -- Four corners, each made of two thick Drawing Line objects.
                data.corners = {}
                for i = 1, 8 do
                    local line = newDrawing("Line")
                    if line then
                        data.corners[i] = line
                        table.insert(data.drawings, line)
                    end
                end
            end
        end
        return data
    end

    removeDrawingESP = function(plr)
        local data = objects[plr]
        if not data then return end
        for _, object in ipairs(data.drawings) do
            pcall(function() object:Remove() end)
        end
        data.icon:Destroy()
        data.text:Destroy()
        objects[plr] = nil
    end

    -- Project only body parts (not accessories/tools), so a large held tool
    -- cannot inflate the box. Works with both R6 and R15 characters.
    local function getBodyRect(char, cam)
        local left, top = math.huge, math.huge
        local right, bottom = -math.huge, -math.huge
        local found = false
        for _, part in ipairs(char:GetChildren()) do
            if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
                local half = part.Size * 0.5
                for _, x in ipairs(signs) do
                    for _, y in ipairs(signs) do
                        for _, z in ipairs(signs) do
                            local point = part.CFrame:PointToWorldSpace(Vector3.new(half.X*x, half.Y*y, half.Z*z))
                            local pos = cam:WorldToViewportPoint(point)
                            -- Avoid enormous or inverted boxes at the near plane.
                            if pos.Z <= 0.1 then return nil end
                            left = math.min(left, pos.X)
                            right = math.max(right, pos.X)
                            top = math.min(top, pos.Y)
                            bottom = math.max(bottom, pos.Y)
                            found = true
                        end
                    end
                end
            end
        end
        if not found or right <= left or bottom <= top then return nil end
        return left - 1, top - 1, right + 1, bottom + 1
    end

    updateDrawingESP = function()
        local cam = workspace.CurrentCamera
        local needDrawings = Settings.TracerESPEnabled or Settings.ESPBoxesEnabled or Settings.ESPHealthEnabled
        if not Settings.ESPEnabled or (not needDrawings and not Settings.ESPToolEnabled) or not cam then
            for _, data in pairs(objects) do hide(data) end
            return
        end
        local targetPlayer = Settings.TracerTargetOnly and getCurrentTargetPlayer() or nil
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= player then
                local data = objects[plr]
                local char = plr.Character
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                local root = char and char:FindFirstChild("HumanoidRootPart")
                local rootPos, onScreen
                if root then rootPos, onScreen = cam:WorldToViewportPoint(root.Position) end
                if not char or not hum or hum.Health <= 0 or not root or not onScreen or rootPos.Z <= 0 then
                    if data then hide(data) end
                else
                    local left, top, right, bottom = getBodyRect(char, cam)
                    if not left then
                        if data then hide(data) end
                    else
                        data = getData(plr, needDrawings)
                        local color = getESPRoleColor(plr)
                        local boxPos = Vector2.new(left, top)
                        local boxSize = Vector2.new(right-left, bottom-top)
                        local boxColor = Settings.ESPBoxUseRoleColor and color or Settings.ESPBoxColor
                        local showFullBox = Settings.ESPBoxesEnabled and Settings.ESPBoxStyle ~= "Corners"
                        local showCorners = Settings.ESPBoxesEnabled and Settings.ESPBoxStyle == "Corners"
                        local showTracer = Settings.TracerESPEnabled and (not Settings.TracerTargetOnly or plr == targetPlayer)
                        if data.tracer then
                            data.tracer.From = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y)
                            data.tracer.To = Vector2.new((left + right) / 2, bottom)
                            data.tracer.Color = Settings.ESPTracerUseRoleColor and color or Settings.ESPTracerColor
                            data.tracer.Thickness = math.max(1, Settings.TracerThickness or 1.5)
                            data.tracer.Visible = showTracer
                        end
                        if data.fill then
                            data.fill.Position, data.fill.Size = boxPos, boxSize
                            data.fill.Color = boxColor
                            data.fill.Visible = Settings.ESPBoxesEnabled and Settings.ESPBoxFillEnabled
                        end
                        if data.outline then
                            data.outline.Position, data.outline.Size = boxPos, boxSize
                            data.outline.Color = Color3.fromRGB(0, 0, 0)
                            data.outline.Thickness = 3
                            data.outline.Visible = showFullBox
                        end
                        if data.box then
                            data.box.Position, data.box.Size = boxPos, boxSize
                            data.box.Color = boxColor
                            data.box.Thickness = 1.5
                            data.box.Visible = showFullBox
                        end
                        if data.corners then
                            local dx, dy = boxSize.X * 0.25, boxSize.Y * 0.25
                            local segments = {
                                {left, top, left + dx, top}, {left, top, left, top + dy},
                                {right, top, right - dx, top}, {right, top, right, top + dy},
                                {left, bottom, left + dx, bottom}, {left, bottom, left, bottom - dy},
                                {right, bottom, right - dx, bottom}, {right, bottom, right, bottom - dy},
                            }
                            for i = 1, 8 do
                                local line, segment = data.corners[i], segments[i]
                                if line then
                                    line.From = Vector2.new(segment[1], segment[2])
                                    line.To = Vector2.new(segment[3], segment[4])
                                    line.Color = boxColor
                                    line.Thickness = 3
                                    line.Visible = showCorners
                                end
                            end
                        end
                        local hpX = left - 5
                        if data.healthBack then
                            data.healthBack.From = Vector2.new(hpX, top)
                            data.healthBack.To = Vector2.new(hpX, bottom)
                            data.healthBack.Color = Color3.fromRGB(0, 0, 0)
                            data.healthBack.Thickness = 4
                            data.healthBack.Visible = Settings.ESPHealthEnabled
                        end
                        if data.health then
                            local fraction = hum.MaxHealth > 0 and math.clamp(hum.Health / hum.MaxHealth, 0, 1) or 0
                            data.health.From = Vector2.new(hpX, bottom)
                            data.health.To = Vector2.new(hpX, bottom - (bottom-top)*fraction)
                            data.health.Color = Color3.fromRGB(255, 0, 0):Lerp(Color3.fromRGB(0, 255, 0), fraction)
                            data.health.Thickness = 2
                            data.health.Visible = Settings.ESPHealthEnabled and fraction > 0
                        end
                        local tool = Settings.ESPToolEnabled and char:FindFirstChildOfClass("Tool") or nil
                        if tool then
                            local texture = tool.TextureId or ""
                            if data.icon.Image ~= texture then data.icon.Image = texture end
                            data.icon.Position = UDim2.fromOffset((left+right)/2 - 14, bottom + 4)
                            data.text.Position = UDim2.fromOffset((left+right)/2 - 90, bottom + 4)
                            data.text.Text = tool.Name
                            data.text.TextColor3 = color
                            -- Roblox can fail to load an icon even if TextureId is set.
                            local showIcon = texture ~= "" and data.icon.IsLoaded
                            data.icon.Visible = texture ~= "" -- allow Roblox to load the image
                            data.text.Visible = not showIcon
                        else
                            data.icon.Visible = false
                            data.text.Visible = false
                        end
                    end
                end
            end
        end
    end
end

-- ============ FOV POSITION ============
local GuiService = game:GetService("GuiService")

local function getAdjustedMousePosition()
    local mousePos = UserInputService:GetMouseLocation()
    local inset = GuiService:GetGuiInset()
    return Vector2.new(mousePos.X - inset.X, mousePos.Y - inset.Y)
end

local function updateFOVPosition()
    if not fovCircle then return end
    fovCircle.AnchorPoint = Vector2.new(0.5, 0.5)

    local usingTouch = UserInputService.TouchEnabled

    if usingTouch then
        fovCircle.Position = UDim2.new(0.5, 0, 0.5, 0)
    else
        local adjustedMousePos = getAdjustedMousePosition()
        fovCircle.Position = UDim2.new(0, adjustedMousePos.X, 0, adjustedMousePos.Y)
    end
end

-- ============ MAIN FUNCTIONS ============
local function isVisible(targetCharacter)
    if not targetCharacter then return false end
    local targetHRP = targetCharacter:FindFirstChild("HumanoidRootPart")
    if not targetHRP then return false end

    local localChar = player.Character
    local localHRP = localChar and localChar:FindFirstChild("HumanoidRootPart")
    if not localHRP then return false end

    local origin = targetHRP.Position
    local direction = localHRP.Position - origin

    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Blacklist
    params.FilterDescendantsInstances = {player.Character, targetCharacter}

    local result = workspace:Raycast(origin, direction, params)
    return result == nil
end

local function isValidTarget(plr)
    if not plr or plr == player then return false end
    if not plr.Character then return false end
    
    if Settings.IgnoreTargets and #Settings.IgnoreTargets > 0 then
        for _, name in ipairs(Settings.IgnoreTargets) do
            if plr.Name == name then
                return false
            end
        end
    end
    
    local hum = plr.Character:FindFirstChildOfClass("Humanoid")
    local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
    if not hum or hum.Health <= 0 or not hrp then return false end
    
    if Settings.FriendCheck and player:IsFriendsWith(plr.UserId) then return false end
    
    if Settings.TeamCheck then
        if player.Team and plr.Team == player.Team then return false end
    end
    
    if plr.Team and Settings.TargetTeams and not Settings.TargetTeams[plr.Team.Name] then
        return false
    end
    
    if Settings.SilentAimRange then
        local localRoot = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        if localRoot then
            local dist = (hrp.Position - localRoot.Position).Magnitude
            if dist > Settings.SilentAimRange then return false end
        end
    end

    if Settings.VisibleCheck then
        if not isVisible(plr.Character) then return false end
    end

    if Settings.ForceFieldCheck then
        if plr.Character:FindFirstChildOfClass("ForceField") then return false end
    end
    
    if Settings.HostileCheck or Settings.TrespassCheck then
        local localTeam = player.Team and player.Team.Name
        local targetTeam = plr.Team and plr.Team.Name
        
        local isGuardOrCriminal = (localTeam == "Guards" or localTeam == "Criminals")
        local isInmate = (targetTeam == "Inmates")
        
        if isGuardOrCriminal and isInmate then
            local hostile = plr.Character:GetAttribute("Hostile")
            local trespass = plr.Character:GetAttribute("Trespassing")
            
            if Settings.HostileCheck and Settings.TrespassCheck then
                if not hostile and not trespass then return false end
            elseif Settings.HostileCheck then
                if not hostile then return false end
            elseif Settings.TrespassCheck then
                if not trespass then return false end
            end
        end
    end
    
    return true
end

-- ============ RANDOM TARGET PART ============
local RandomPartNames = {"Head", "Torso", "Left Arm", "Right Arm", "Left Leg", "Right Leg", "HumanoidRootPart"}
local CurrentRandomPart = "HumanoidRootPart"

task.spawn(function()
    while true do
        if Settings.TargetPart == "Random" then
            CurrentRandomPart = RandomPartNames[math.random(1, #RandomPartNames)]
        end
        task.wait(0.5)
    end
end)

local function getEffectiveTargetPart()
    if Settings.TargetPart == "Random" then
        return CurrentRandomPart
    end
    return Settings.TargetPart
end

local function getClosestTarget()
    if Settings.TargetOnPlayer and #Settings.TargetOnPlayer > 0 then
        local closestTargetPart = nil
        local closestTargetDist = math.huge
        
        for _, targetName in ipairs(Settings.TargetOnPlayer) do
            local targetPlr = Players:FindFirstChild(targetName)
            if targetPlr and isValidTarget(targetPlr) then
                local part = targetPlr.Character:FindFirstChild(getEffectiveTargetPart()) or targetPlr.Character:FindFirstChild("HumanoidRootPart")
                if part then
                    local screenPos, onScreen = camera:WorldToViewportPoint(part.Position)
                    if onScreen then
                        local screenCenter = Vector2.new(camera.ViewportSize.X/2, camera.ViewportSize.Y/2)
                        local mousePos = getAdjustedMousePosition()
                        local useMouse = not UserInputService.TouchEnabled
                        local screenDist
                        if useMouse then
                            screenDist = (Vector2.new(screenPos.X, screenPos.Y) - Vector2.new(mousePos.X, mousePos.Y)).Magnitude
                        else
                            screenDist = (Vector2.new(screenPos.X, screenPos.Y) - screenCenter).Magnitude
                        end
                        
                        if screenDist < closestTargetDist then
                            closestTargetPart = part
                            closestTargetDist = screenDist
                        end
                    end
                end
            end
        end
        
        if closestTargetPart then
            return closestTargetPart
        end
        return nil
    end
    
    local localRoot = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    if not localRoot then return nil end
    
    local screenCenter = Vector2.new(camera.ViewportSize.X/2, camera.ViewportSize.Y/2)
    local mousePos = getAdjustedMousePosition()
    local useMouse = not UserInputService.TouchEnabled
    
    local closest = nil
    local shortestDistance = math.huge
    
    if Settings.AimMode == "Distance" then
        for _, plr in ipairs(Players:GetPlayers()) do
            if isValidTarget(plr) then
                local part = plr.Character:FindFirstChild(getEffectiveTargetPart()) or plr.Character:FindFirstChild("HumanoidRootPart")
                if part then
                    local worldDist = (part.Position - localRoot.Position).Magnitude
                    if worldDist < shortestDistance then
                        closest = part
                        shortestDistance = worldDist
                    end
                end
            end
        end
        return closest
    end
    
    for _, plr in ipairs(Players:GetPlayers()) do
        if isValidTarget(plr) then
            local part = plr.Character:FindFirstChild(getEffectiveTargetPart()) or plr.Character:FindFirstChild("HumanoidRootPart")
            if part then
                local screenPos, onScreen = camera:WorldToViewportPoint(part.Position)
                if onScreen then
                    local screenDist
                    if useMouse then
                        screenDist = (Vector2.new(screenPos.X, screenPos.Y) - Vector2.new(mousePos.X, mousePos.Y)).Magnitude
                    else
                        screenDist = (Vector2.new(screenPos.X, screenPos.Y) - screenCenter).Magnitude
                    end
                    
                    if screenDist <= Settings.FOVRadius and screenDist < shortestDistance then
                        closest = part
                        shortestDistance = screenDist
                    end
                end
            end
        end
    end
    return closest
end

-- ============ SILENT AIM HOOK ============
-- Silent Aim Method by 7zz
local ExpectedArguments = {
    FindPartOnRayWithIgnoreList = {
        ArgCountRequired = 3,
        Args = { "Instance", "Ray", "table", "boolean", "boolean" }
    },
    FindPartOnRayWithWhitelist = {
        ArgCountRequired = 3,
        Args = { "Instance", "Ray", "table", "boolean" }
    },
    FindPartOnRay = {
        ArgCountRequired = 2,
        Args = { "Instance", "Ray", "Instance", "boolean", "boolean" }
    },
    Raycast = {
        ArgCountRequired = 3,
        Args = { "Instance", "Vector3", "Vector3", "RaycastParams" }
    }
}

local function CalculateChance(percentage)
    return math.random() * 100 < math.clamp(tonumber(percentage) or 0, 0, 100)
end

local function ValidateArguments(Args, RayMethod)
    local Matches = 0
    if #Args < RayMethod.ArgCountRequired then return false end
    for Pos, Argument in next, Args do
        if typeof(Argument) == RayMethod.Args[Pos] then
            Matches = Matches + 1
        end
    end
    return Matches >= RayMethod.ArgCountRequired
end

-- ============ PING / FRAME-TIME PREDICTION ============
-- GetNetworkPing is a round-trip measurement in seconds. We use half for
-- an approximate one-way delay plus half a measured frame. FPS is NOT a
-- measure of network latency and is not treated as one.
local getPredictionPoint, updatePredictionFrame
do
    local frameTime = 1 / 60
    local roundTrip = 0
    task.spawn(function()
        while task.wait(1) do
            local ok, ping = pcall(function() return player:GetNetworkPing() end)
            if ok and type(ping) == "number" and ping == ping and ping >= 0 and ping < math.huge then
                ping = math.clamp(ping, 0, 1)
                roundTrip = roundTrip == 0 and ping or (roundTrip * 0.8 + ping * 0.2)
            end
        end
    end)

    updatePredictionFrame = function(dt)
        if type(dt) ~= "number" or dt ~= dt or dt <= 0 then return end
        local sample = math.clamp(dt, 1 / 240, 1 / 15)
        frameTime = frameTime * 0.9 + sample * 0.1
    end

    getPredictionPoint = function(part)
        local base = smoothedTargetPosition or part.Position
        if Settings.PredictionEnabled then
            local char = part.Parent
            local root = char and char:FindFirstChild("HumanoidRootPart")
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            local velocity = (root or part).AssemblyLinearVelocity
            local lead = math.clamp((roundTrip * 0.5 + frameTime * 0.5) * (Settings.PredictionStrength or 1), 0, 0.25)
            if velocity.Magnitude > 200 then velocity = velocity.Unit * 200 end
            local offset = velocity * lead
            if hum and hum.FloorMaterial == Enum.Material.Air then
                offset = offset - Vector3.new(0, workspace.Gravity * lead * lead * 0.5, 0)
            end
            if offset.Magnitude > 12 then offset = offset.Unit * 12 end
            base = base + offset
        end
        -- These guns use a local raycast. A point outside the currently
        -- rendered part would often miss it entirely, so keep the predicted
        -- point inside the current hitbox instead of fabricating a hit.
        local point = part.CFrame:PointToObjectSpace(base)
        local half = part.Size * 0.4
        point = Vector3.new(math.clamp(point.X, -half.X, half.X),
                            math.clamp(point.Y, -half.Y, half.Y),
                            math.clamp(point.Z, -half.Z, half.Z))
        return part.CFrame:PointToWorldSpace(point)
    end
end

local function getSpreadDirection(origin, originalDirection, hitPart)
    if typeof(hitPart) ~= "Instance" or not hitPart.Parent then return originalDirection end
    local distance = originalDirection.Magnitude
    if distance <= 0 then return originalDirection end
    local direction = getPredictionPoint(hitPart) - origin
    if direction.Magnitude <= 0 or direction.Magnitude > distance then return originalDirection end
    return direction.Unit * distance
end

local function getRedirectedDirection(origin, originalDirection)
    if currentTarget and currentTarget.Parent then
        return getSpreadDirection(origin, originalDirection, currentTarget)
    end
    return nil
end

-- ============ HIT LOGS ============
local function registerHit(result)
    if not result then return end

    local hitPart
    if typeof(result) == "Instance" then
        hitPart = result
    elseif typeof(result) == "table" and result.Instance then
        hitPart = result.Instance
    end

    if not hitPart or not hitPart:IsA("BasePart") then return end

local char = hitPart:FindFirstAncestorOfClass("Model")
if not char then return end

local hitPlayer = Players:GetPlayerFromCharacter(char)
    if not hitPlayer or hitPlayer == player then return end

    if Settings.HitLogsEnabled then
        Library:Notify({
            Title = "Hit Logs",
            Description = "You hit " .. hitPlayer.Name,
            Time = 3,
        })
    end

    playHitSound()
end

local function isLocalPlayerShooting(Arguments, Method, Origin, OriginalDirection)
    local LocalChar = player.Character
    if not LocalChar then return false end

    local rayLength = OriginalDirection and OriginalDirection.Magnitude or 0

    if Origin and (Origin - camera.CFrame.Position).Magnitude <= 2 then
        if rayLength < 30 then
            return false
        end
    end

    local ignoreList = nil
    if Method == "Raycast" then
        local params = Arguments[4]
        if typeof(params) == "RaycastParams" then
            ignoreList = params.FilterDescendantsInstances
        end
    elseif Method == "FindPartOnRayWithIgnoreList" then
        if typeof(Arguments[3]) == "table" then
            ignoreList = Arguments[3]
        end
    elseif Method == "FindPartOnRay" or Method == "findPartOnRay" then
        if typeof(Arguments[3]) == "table" then
            ignoreList = Arguments[3]
        elseif typeof(Arguments[4]) == "table" then
            ignoreList = Arguments[4]
        end
    end

    if ignoreList then
        for _, inst in next, ignoreList do
            if inst == LocalChar then
                return true
            end
        end
    end

    if Origin and (Origin - camera.CFrame.Position).Magnitude <= 2 then
        return true
    end

    return false
end

local function tryGetOriginDirection(Method, Arguments)
    if Method == "FindPartOnRayWithIgnoreList" or Method == "FindPartOnRayWithWhitelist"
        or Method == "FindPartOnRay" or Method == "findPartOnRay" then
        local A_Ray = Arguments[2]
        if typeof(A_Ray) == "Ray" then
            return A_Ray.Origin, A_Ray.Direction
        end
    elseif Method == "Raycast" then
        local A_Origin = Arguments[2]
        local A_Direction = Arguments[3]
        if typeof(A_Origin) == "Vector3" and typeof(A_Direction) == "Vector3" then
            return A_Origin, A_Direction
        end
    end
    return nil, nil
end

local GunStorage = game:GetService("ReplicatedStorage")
local oldNamecall
oldNamecall = hookmetamethod(game, "__namecall", newcclosure(function(...)
    local Method = getnamecallmethod()
    local Arguments = table.pack(...)
    local self = Arguments[1]

    if Method == "Play" and self.ClassName == "Sound" and not checkcaller() then
        local tool = self.Parent and self.Parent.Parent
        local localChar = player.Character
        if localChar and tool and tool.Parent == localChar and tool.ClassName == "Tool" and tool:GetAttribute("ToolType") == "Gun" then
            local soundClone = self:Clone()
            soundClone.Parent = camera
            soundClone.Playing = true
            task.delay(5, soundClone.Destroy, soundClone)
            return
        end
    end

    -- Match only the game's GunRemotes/ShootEvent without making namecalls
    -- while routing unrelated calls through this hook.
    if Method == "FireServer" and self.Name == "ShootEvent"
        and self.Parent and self.Parent.Name == "GunRemotes"
        and self.Parent.Parent == GunStorage then
        local fireServer = self.FireServer
        local bulletData = Arguments[2]
        -- Executor-originated calls (including Auto Shoot) keep their own data.
        if not checkcaller() and Settings.Enabled and type(bulletData) == "table"
            and CalculateChance(Settings.HitChance) then
            -- If the game changes its payload or a character despawns, pass the
            -- original shot through rather than breaking the weapon.
            local ok, redirected = pcall(function()
                local target = currentTarget
                if not target or not target:IsA("BasePart") or not target.Parent then return nil end
                local targetChar = target.Parent
                local hum = targetChar:FindFirstChildOfClass("Humanoid")
                local targetPlayer = Players:GetPlayerFromCharacter(targetChar)
                local char = player.Character
                local head = char and char:FindFirstChild("Head")
                local weapon = char and char:FindFirstChildOfClass("Tool")
                local range = weapon and tonumber(weapon:GetAttribute("Range")) or 1000
                if not (targetPlayer and hum and hum.Health > 0 and head and weapon)
                    or (target.Position - head.Position).Magnitude > math.min(range, Settings.SilentAimRange or range) then
                    return nil
                end
                local point = getPredictionPoint(target)
                local copyData = table.clone(bulletData)
                local changed = false
                for index, pellet in ipairs(bulletData) do
                    if type(pellet) == "table" and typeof(pellet[1]) == "Vector3"
                        and typeof(pellet[2]) == "Vector3"
                        and (point - pellet[1]).Magnitude <= range then
                        local copy = table.clone(pellet)
                        copy[2] = point
                        copy[3] = target
                        copyData[index] = copy
                        changed = true
                    end
                end
                return changed and copyData or nil
            end)
            if ok and redirected then Arguments[2] = redirected end
        end
        local logged = Arguments[2]
        local pellet = type(logged) == "table" and logged[1] or nil
        local hitInstance = type(pellet) == "table" and pellet[3] or nil
        if typeof(hitInstance) == "Instance" then
            task.defer(function()
                if hitInstance.Parent then registerHit(hitInstance) end
            end)
        end
        -- Do not reuse __namecall after the target/range lookups above: some
        -- executors replace its method context on a nested namecall. Calling
        -- the captured RemoteEvent method directly sends this shot exactly once.
        return fireServer(self, table.unpack(Arguments, 2, Arguments.n))
    end
    return oldNamecall(...)
end))

-- ============ MAIN LOOP ============
task.spawn(function()
    while task.wait(0.1) do
        if Settings.Enabled then
            currentTarget = getClosestTarget()
        else
            currentTarget = nil
        end
    end
end)

-- ============ AUTO ARREST CURRENT TARGET ============
-- Uses the same target and checks as Silent Aim. InvokeServer is performed by
-- one worker, so a slow server cannot create overlapping arrest requests.
task.spawn(function()
    local warnedRemote = false
    local warnedInvoke = false
    while task.wait(1) do
        if Settings.AutoArrestEnabled and Settings.Enabled then
            local target = getCurrentTargetPlayer()
            local char = target and target.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            if target and target ~= player and target.Parent == Players and hum and hum.Health > 0 then
                local remotes = game:GetService("ReplicatedStorage"):FindFirstChild("Remotes")
                local remote = remotes and remotes:FindFirstChild("ArrestPlayer")
                if remote and remote:IsA("RemoteFunction") then
                    warnedRemote = false
                    local ok, err = pcall(function()
                        remote:InvokeServer(target, 1)
                    end)
                    if ok then
                        warnedInvoke = false
                    elseif not warnedInvoke then
                        warnedInvoke = true
                        warn("DaDa Auto Arrest: " .. tostring(err))
                    end
                elseif not warnedRemote then
                    warnedRemote = true
                    Library:Notify({Title = "DaDa", Description = "Remotes.ArrestPlayer was not found or is not a RemoteFunction", Time = 5})
                end
            end
        else
            warnedRemote = false
            warnedInvoke = false
        end
    end
end)

local MaxSmoothTime = 1.5
local lastSmoothedTarget = nil

RunService.RenderStepped:Connect(function(deltaTime)
    updatePredictionFrame(deltaTime)
    if workspace.CurrentCamera then camera = workspace.CurrentCamera end
    if workspace.CurrentCamera then
        if Settings.CameraFOVEnabled and Settings.CameraFOV then
            workspace.CurrentCamera.FieldOfView = Settings.CameraFOV
        else
            workspace.CurrentCamera.FieldOfView = defaultCameraFOV
        end
    end

    updateFOVPosition()
    
    if fovCircle then
        fovCircle.Visible = Settings.Enabled and Settings.FOVEnabled
        fovCircle.Size = UDim2.new(0, Settings.FOVRadius * 2, 0, Settings.FOVRadius * 2)
        if fovCircle:FindFirstChild("UIStroke") then
            fovCircle.UIStroke.Thickness = Settings.FOVThickness
        end
    end
    
    if Settings.Enabled and currentTarget and currentTarget.Parent then
        if not smoothedTargetPosition or lastSmoothedTarget ~= currentTarget then
            smoothedTargetPosition = currentTarget.Position
        else
            local tau = Settings.Smoothing * MaxSmoothTime
            local alpha = 1
            if tau > 0.0001 then
                alpha = 1 - math.exp(-deltaTime / tau)
            end
            smoothedTargetPosition = smoothedTargetPosition:Lerp(currentTarget.Position, alpha)
        end
        lastSmoothedTarget = currentTarget
    else
        smoothedTargetPosition = nil
        lastSmoothedTarget = nil
    end
    
    updateDrawingESP()
end)

local function resetAllHighlights()
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= player and plr.Character then
            local highlight = plr.Character:FindFirstChild("ESPHighlight")
            if highlight and highlight:IsA("Highlight") then
                local color = getESPRoleColor(plr)
                highlight.FillColor = Settings.ESPChamsUseRoleColor and color or Settings.ESPChamsColor
                highlight.OutlineColor = Settings.ESPOutlineUseRoleColor and color or Settings.ESPOutlineColor
                highlight.FillTransparency = Settings.ESPChamsEnabled and 0.5 or 1
                highlight.OutlineTransparency = Settings.ESPOutlineEnabled and 0 or 1
                highlight.Enabled = Settings.ESPEnabled and (Settings.ESPChamsEnabled or Settings.ESPOutlineEnabled)
            end
            local head = plr.Character:FindFirstChild("Head")
            local billboard = head and head:FindFirstChild("ESPNameTag")
            local label = billboard and (billboard:FindFirstChild("NameLabel") or billboard:FindFirstChildOfClass("TextLabel"))
            if label then
                label.Text = plr.DisplayName
                label.TextColor3 = Settings.ESPNameUseRoleColor and getESPRoleColor(plr) or Settings.ESPNameColor
                label.TextSize = Settings.ESPNameTextSize or 10
            end
        end
    end
end

local function ensureTargetNameTag(head)
    local billboard = head:FindFirstChild("ESPTargetNameTag")
    if not billboard then
        billboard = Instance.new("BillboardGui")
        billboard.Name = "ESPTargetNameTag"
        billboard.Size = UDim2.new(0, 200, 0, 30)
        billboard.StudsOffset = Vector3.new(0, 1.5, 0)
        billboard.AlwaysOnTop = true
        billboard.Parent = head

        local label = Instance.new("TextLabel")
        label.Name = "TargetLabel"
        label.BackgroundTransparency = 1
        label.Size = UDim2.new(1, 0, 1, 0)
        label.Text = Settings.TargetCustomText or "Target"
        label.Font = Enum.Font.GothamBold
        label.TextStrokeTransparency = 0
        label.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
        label.Parent = billboard
    end
    return billboard
end

local function updateTargetNameTag(targetPlayer)
    if lastTargetPlayer and lastTargetPlayer ~= targetPlayer and lastTargetPlayer.Character then
        local oldHead = lastTargetPlayer.Character:FindFirstChild("Head")
        if oldHead then
            local oldBillboard = oldHead:FindFirstChild("ESPTargetNameTag")
            if oldBillboard then oldBillboard:Destroy() end
        end
    end

    if not targetPlayer or not targetPlayer.Character then return end
    local head = targetPlayer.Character:FindFirstChild("Head")
    if not head then return end

    if Settings.ESPTargetNameEnabled then
        local billboard = ensureTargetNameTag(head)
        local label = billboard:FindFirstChild("TargetLabel")
        if label then
            label.TextColor3 = Settings.ESPTargetTextColor or Color3.fromRGB(255, 182, 255)
            label.TextSize = Settings.ESPTargetNameTextSize or 12
            label.Text = Settings.TargetCustomText or "Target"
        end
    else
        local billboard = head:FindFirstChild("ESPTargetNameTag")
        if billboard then billboard:Destroy() end
    end
end

getgenv().SetTargetCustomText = function(text)
    if not text or text == "" then
        text = "Target"
    end
    Settings.TargetCustomText = text

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr.Character then
            local head = plr.Character:FindFirstChild("Head")
            if head then
                local billboard = head:FindFirstChild("ESPTargetNameTag")
                if billboard then
                    local label = billboard:FindFirstChild("TargetLabel")
                    if label then
                        label.Text = text
                    end
                end
            end
        end
    end
end

local function updateESPSync()
    if not Settings.ESPEnabled then
        return
    end
    
    resetAllHighlights()
    
    local targetPlayer = getCurrentTargetPlayer()
    
    updateTargetNameTag(targetPlayer)
    
    lastTargetPlayer = targetPlayer
end

RunService.RenderStepped:Connect(function()
    if Settings.ESPEnabled then
        updateESPSync()
    end
end)

-- ============ ESP AUTO REFRESH ============
task.spawn(function()
    while task.wait(0.5) do
        if Settings.ESPEnabled then
            for _, plr in ipairs(Players:GetPlayers()) do
                if plr ~= player and plr.Character then
                    local hum = plr.Character:FindFirstChildOfClass("Humanoid")
                    if hum and hum.Health > 0 then
                        applyESP(plr)
                    else
                        removeESP(plr)
                    end
                end
            end
        end
    end
end)

-- ============ SPINBOT ============
RunService.RenderStepped:Connect(function()
    if Settings.SpinbotSpeed > 0 then
        local char = player.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if hrp then
            hrp.CFrame = hrp.CFrame * CFrame.Angles(0, math.rad(Settings.SpinbotSpeed), 0)
        end
    end
end)

-- ============ NOCLIP ============
pcall(function()
    local hook = newcclosure(function() end)
    for _, obj in next, getgc(false) do
        if typeof(obj) == "function" then
            local ok, source = pcall(debug.info, obj, "s")
            if ok and source and source:find("CharacterCollision") then
                pcall(hookfunction, obj, hook)
            end
        end
    end
end)

local noclipConnection = nil

local function noclipStep()
    local char = player.Character
    if not char then return end
    for _, part in ipairs(char:GetDescendants()) do
        if part:IsA("BasePart") and part.CanCollide then
            part.CanCollide = false
        end
    end
end

local function startNoclip()
    if noclipConnection then return end
    noclipConnection = RunService.Stepped:Connect(noclipStep)
end

local function stopNoclip()
    if noclipConnection then
        noclipConnection:Disconnect()
        noclipConnection = nil
    end
end

getgenv().SetNoclipEnabled = function(v)
    Settings.NoclipEnabled = v == true
    if Settings.NoclipEnabled then
        startNoclip()
    else
        stopNoclip()
    end
end

-- ============ INFINITE JUMP ============
UserInputService.JumpRequest:Connect(function()
    if Settings.InfiniteJumpEnabled then
        local char = player.Character
        local humanoid = char and char:FindFirstChildOfClass("Humanoid")
        if humanoid then
            humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
        end
    end
end)

getgenv().SetInfiniteJumpEnabled = function(v)
    Settings.InfiniteJumpEnabled = v == true
end

-- ============ CFRAME SPEED AND JUMP BOOST ============
-- These add small CFrame offsets to ordinary movement; no WalkSpeed or
-- JumpPower is written. Large values may be corrected by the server.
do
    local jumpRemaining = 0
    local jumpCharacter = nil
    local JUMP_DURATION = 0.30
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    pcall(function() params.RespectCanCollide = true end)

    UserInputService.JumpRequest:Connect(function()
        if not Settings.CFrameJumpEnabled or jumpRemaining > 0 then return end
        local char = player.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if not hum or not root or hum.Health <= 0 or hum.Sit or Settings.InvisibleEnabled then return end
        if hum.FloorMaterial ~= Enum.Material.Air or Settings.InfiniteJumpEnabled then
            jumpCharacter = char
            jumpRemaining = JUMP_DURATION
        end
    end)

    RunService.Heartbeat:Connect(function(dt)
        local char = player.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if not char or not hum or not root or hum.Health <= 0 or hum.Sit or Settings.InvisibleEnabled then
            jumpRemaining, jumpCharacter = 0, nil
            return
        end
        dt = math.clamp(dt, 0, 1 / 20) -- avoid giant steps after lag spikes
        params.FilterDescendantsInstances = {char}
        if Settings.CFrameSpeedEnabled and hum.MoveDirection.Magnitude > 0 then
            local move = hum.MoveDirection * math.max(0, Settings.CFrameSpeed or 0) * dt
            if move.Magnitude > 0 and not Settings.NoclipEnabled then
                local padding = math.max(root.Size.X, root.Size.Z) * 0.5
                local hit = workspace:Raycast(root.Position, move.Unit * (move.Magnitude + padding), params)
                if hit then move = move.Unit * math.max(0, math.min(move.Magnitude, hit.Distance - padding)) end
            end
            root.CFrame = root.CFrame + move
        end
        if not Settings.CFrameJumpEnabled or jumpCharacter ~= char then
            jumpRemaining, jumpCharacter = 0, nil
        elseif jumpRemaining > 0 then
            local elapsed = math.min(dt, jumpRemaining)
            local boost = math.max(0, Settings.CFrameJumpBoost or 0)
            -- Linear taper provides a short lift; normal gravity handles descent.
            local height = boost * elapsed * (jumpRemaining / JUMP_DURATION)
            local head = char:FindFirstChild("Head")
            if height > 0 and not Settings.NoclipEnabled and head then
                local padding = head.Size.Y * 0.5 + 0.1
                local hit = workspace:Raycast(head.Position, Vector3.new(0, height + padding, 0), params)
                if hit then height = math.max(0, math.min(height, hit.Distance - padding)) end
            end
            if height > 0 then root.CFrame = root.CFrame + Vector3.new(0, height, 0) end
            jumpRemaining = math.max(0, jumpRemaining - elapsed)
        end
    end)
end

-- ============ INVISIBLE ============
-- Method by A2Flacko
local InvisibleRealCFrame = nil
local InvisibleAnimationTrack = nil
local InvisibleRenderKey = "PrecisionInvisibleRender"
local InvisibleOriginalTransparency = {}
local InvisibleOriginalCanCollide = {}

local function loadInvisibleAnimation(character)
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if not humanoid then return nil end
    local animator = humanoid:FindFirstChildOfClass("Animator")
    if not animator then return nil end
    local isR15 = humanoid.RigType == Enum.HumanoidRigType.R15
    local animation = Instance.new("Animation")
    animation.AnimationId = isR15 and "rbxassetid://18665825805" or "rbxassetid://215384594"
    local track = animator:LoadAnimation(animation)
    track.Priority = Enum.AnimationPriority.Action4
    track:Play(0, 0.001, 0)
    animation:Destroy()
    task.delay(0, function()
        track.TimePosition = isR15 and 1.95 or 0.4
    end)
    return track
end

local function stopInvisible()
    pcall(function()
        RunService:UnbindFromRenderStep(InvisibleRenderKey)
    end)
    if InvisibleAnimationTrack then
        InvisibleAnimationTrack:Stop()
        InvisibleAnimationTrack:Destroy()
        InvisibleAnimationTrack = nil
    end
    local character = player.Character
    local rootPart = character and character:FindFirstChild("HumanoidRootPart")
    if rootPart and InvisibleRealCFrame then
        rootPart.CFrame = InvisibleRealCFrame
        local currentVelocity = rootPart.AssemblyLinearVelocity
        rootPart.AssemblyLinearVelocity = Vector3.new(currentVelocity.X, 0, currentVelocity.Z)
    end
    InvisibleRealCFrame = nil

    if character then
        for _, part in ipairs(character:GetDescendants()) do
            if part:IsA("BasePart") and part ~= rootPart then
                if InvisibleOriginalTransparency[part] ~= nil then
                    part.Transparency = InvisibleOriginalTransparency[part]
                end
                if InvisibleOriginalCanCollide[part] ~= nil then
                    part.CanCollide = InvisibleOriginalCanCollide[part]
                end
            end
        end
        if rootPart then
            rootPart.Transparency = 1
        end
    end
    table.clear(InvisibleOriginalTransparency)
    table.clear(InvisibleOriginalCanCollide)
end

local function startInvisible()
    local character = player.Character
    if not character then return end
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    local rootPart = character:FindFirstChild("HumanoidRootPart")
    if not humanoid or not rootPart then return end

    InvisibleAnimationTrack = loadInvisibleAnimation(character)
    InvisibleRealCFrame = nil

    table.clear(InvisibleOriginalTransparency)
    table.clear(InvisibleOriginalCanCollide)
    for _, part in ipairs(character:GetDescendants()) do
        if part:IsA("BasePart") and part ~= rootPart then
            InvisibleOriginalTransparency[part] = part.Transparency
            InvisibleOriginalCanCollide[part] = part.CanCollide
            part.Transparency = 0.5
            part.CanCollide = false
        end
    end
    rootPart.Transparency = 1

    pcall(function()
        RunService:UnbindFromRenderStep(InvisibleRenderKey)
    end)

    RunService:BindToRenderStep(InvisibleRenderKey, Enum.RenderPriority.Camera.Value - 1, function()
        if Settings.InvisibleEnabled and InvisibleRealCFrame and rootPart.Parent then
            rootPart.CFrame = InvisibleRealCFrame
            if InvisibleAnimationTrack then
                InvisibleAnimationTrack:AdjustWeight(0.001)
            end
        end
    end)
end

RunService.Heartbeat:Connect(function()
    if not Settings.InvisibleEnabled then return end
    local character = player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local rootPart = character and character:FindFirstChild("HumanoidRootPart")
    if not humanoid or not rootPart then return end

    local isR15 = humanoid.RigType == Enum.HumanoidRigType.R15
    local dropOffset = humanoid.HipHeight + (rootPart.Size.Y / 2) - 1
    InvisibleRealCFrame = rootPart.CFrame
    rootPart.CFrame = (rootPart.CFrame - Vector3.new(0, dropOffset, 0)) * CFrame.Angles(math.rad(isR15 and 180 or 90), 0, 0)
    local currentVelocity = rootPart.AssemblyLinearVelocity
    rootPart.AssemblyLinearVelocity = Vector3.new(currentVelocity.X, 0, currentVelocity.Z)
    if InvisibleAnimationTrack then
        InvisibleAnimationTrack:AdjustWeight(100)
    end
end)

player.CharacterAdded:Connect(function(character)
    if Settings.InvisibleEnabled then
        task.wait(0.5)
        startInvisible()
    end
end)

getgenv().SetInvisibleEnabled = function(v)
    Settings.InvisibleEnabled = v == true
    if Settings.InvisibleEnabled then
        startInvisible()
    else
        stopInvisible()
    end
end

local AntiInvisibleThreads = {}
local AntiInvisibleConnections = {}
local AntiInvisibleWhitelist = {
    ["http://www.roblox.com/asset/?id=125750702"] = true,
    ["http://www.roblox.com/asset/?id=128777973"] = true,
    ["http://www.roblox.com/asset/?id=128853357"] = true,
    ["http://www.roblox.com/asset/?id=129423030"] = true,
    ["http://www.roblox.com/asset/?id=129423131"] = true,
    ["http://www.roblox.com/asset/?id=129967390"] = true,
    ["http://www.roblox.com/asset/?id=129967478"] = true,
    ["http://www.roblox.com/asset/?id=178130996"] = true,
    ["http://www.roblox.com/asset/?id=180426354"] = true,
    ["http://www.roblox.com/asset/?id=180435571"] = true,
    ["http://www.roblox.com/asset/?id=180435792"] = true,
    ["http://www.roblox.com/asset/?id=180436148"] = true,
    ["http://www.roblox.com/asset/?id=180436334"] = true,
    ["http://www.roblox.com/asset/?id=182393478"] = true,
    ["http://www.roblox.com/asset/?id=182435998"] = true,
    ["http://www.roblox.com/asset/?id=182436842"] = true,
    ["http://www.roblox.com/asset/?id=182436935"] = true,
    ["http://www.roblox.com/asset/?id=182491037"] = true,
    ["http://www.roblox.com/asset/?id=182491065"] = true,
    ["http://www.roblox.com/asset/?id=182491248"] = true,
    ["http://www.roblox.com/asset/?id=182491277"] = true,
    ["http://www.roblox.com/asset/?id=182491368"] = true,
    ["http://www.roblox.com/asset/?id=182491423"] = true,
    ["rbxassetid://279227693"] = true,
    ["rbxassetid://279229192"] = true,
    ["rbxassetid://287112271"] = true,
    ["rbxassetid://388723916"] = true,
    ["rbxassetid://388726667"] = true,
    ["rbxassetid://389472570"] = true,
    ["rbxassetid://405194080"] = true,
    ["rbxassetid://405212265"] = true,
    ["rbxassetid://481088553"] = true,
    ["rbxassetid://481089053"] = true,
    ["rbxassetid://484200742"] = true,
    ["rbxassetid://484926359"] = true,
    ["rbxassetid://83690472549256"] = true,
    ["rbxassetid://107176344504758"] = true,
    ["rbxassetid://111090572475133"] = true,
    ["rbxassetid://113267949064300"] = true,
    ["rbxassetid://131326339350805"] = true,
    ["rbxassetid://18665825805"] = true,
    ["rbxassetid://215384594"] = true,
}

pcall(function()
    for _, animation in ipairs(game:GetService("ReplicatedStorage"):GetDescendants()) do
        if animation:IsA("Animation") then
            AntiInvisibleWhitelist[animation.AnimationId] = true
        end
    end
end)

local function watchAnimationTrack(track)
    local animationId = track.Animation and track.Animation.AnimationId
    if not animationId or AntiInvisibleWhitelist[animationId] then return end
    if AntiInvisibleThreads[track] then
        task.cancel(AntiInvisibleThreads[track])
    end
    AntiInvisibleThreads[track] = task.spawn(function()
        repeat
            track:AdjustWeight(0, 0)
            task.wait()
        until not (track.IsPlaying and Settings.AntiInvisibleEnabled)
        AntiInvisibleThreads[track] = nil
    end)
end

local function hookCharacterAnimations(character)
    local humanoid = character:WaitForChild("Humanoid", 5)
    if not humanoid then return end
    local animator = humanoid:WaitForChild("Animator", 5)
    if not animator then return end

    local connection = animator.AnimationPlayed:Connect(function(track)
        if Settings.AntiInvisibleEnabled then
            watchAnimationTrack(track)
        end
    end)
    AntiInvisibleConnections[character] = connection

    for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
        if Settings.AntiInvisibleEnabled then
            watchAnimationTrack(track)
        end
    end
end

local function hookPlayerAnimations(plr)
    if plr == player then return end
    if plr.Character then
        task.spawn(hookCharacterAnimations, plr.Character)
    end
    plr.CharacterAdded:Connect(function(character)
        task.spawn(hookCharacterAnimations, character)
    end)
end

for _, plr in ipairs(Players:GetPlayers()) do
    hookPlayerAnimations(plr)
end
Players.PlayerAdded:Connect(hookPlayerAnimations)

getgenv().SetAntiInvisibleEnabled = function(v)
    Settings.AntiInvisibleEnabled = v == true
end

local HeadlessMeshId = "rbxassetid://1095708"
local KorbloxMeshId = "rbxassetid://101851696"
local KorbloxTextureId = "rbxassetid://101851254"

local function applyHeadless(character)
    local head = character:FindFirstChild("Head")
    if not head then return end

    head.Transparency = 1
    head.CanCollide = false

    local face = head:FindFirstChildOfClass("Decal")
    if face then face:Destroy() end

    for _, v in ipairs(head:GetChildren()) do
        if v:IsA("SpecialMesh") or v:IsA("CharacterMesh") then
            v:Destroy()
        end
    end

    local mesh = Instance.new("SpecialMesh")
    mesh.MeshType = Enum.MeshType.FileMesh
    mesh.MeshId = HeadlessMeshId
    mesh.Scale = Vector3.new(0.001, 0.001, 0.001)
    mesh.Parent = head
end

local function applyKorblox(character)
    local rightLeg = character:FindFirstChild("Right Leg")
    if not rightLeg then return end

    for _, v in ipairs(rightLeg:GetChildren()) do
        if v:IsA("SpecialMesh") or v:IsA("CharacterMesh") then
            v:Destroy()
        end
    end

    local mesh = Instance.new("SpecialMesh")
    mesh.MeshType = Enum.MeshType.FileMesh
    mesh.MeshId = KorbloxMeshId
    mesh.TextureId = KorbloxTextureId
    mesh.Scale = Vector3.new(1, 1, 1)
    mesh.Parent = rightLeg
end

getgenv().SetHeadlessEnabled = function(v)
    Settings.HeadlessEnabled = v == true
    if Settings.HeadlessEnabled and player.Character then
        applyHeadless(player.Character)
    end
end

getgenv().SetKorbloxEnabled = function(v)
    Settings.KorbloxEnabled = v == true
    if Settings.KorbloxEnabled and player.Character then
        applyKorblox(player.Character)
    end
end

player.CharacterAdded:Connect(function(character)
    task.wait(1)
    if Settings.HeadlessEnabled then
        applyHeadless(character)
    end
    if Settings.KorbloxEnabled then
        applyKorblox(character)
    end
end)

-- ============ ANTI SIT ============
local antiSitConnections = {}

local function disconnectAntiSit()
    for _, connection in antiSitConnections do
        connection:Disconnect()
    end
    antiSitConnections = {}
end

local function hookAntiSit(char)
    disconnectAntiSit()

    local humanoid = char:WaitForChild("Humanoid", 5)
    if not humanoid then return end

    table.insert(antiSitConnections, humanoid.Seated:Connect(function(active, seatPart)
        if not Settings.AntiSitEnabled then return end
        if active and seatPart and not seatPart:IsA("VehicleSeat") then
            humanoid.Jump = true
            humanoid.Sit = false
        end
    end))
end

hookAntiSit(player.Character)
player.CharacterAdded:Connect(hookAntiSit)

getgenv().SetAntiSitEnabled = function(v)
    Settings.AntiSitEnabled = v == true
end

-- ============ ANTI-TASE ============
-- Method by IsaTheNoob
local antiTaseEnabled = false
local antiTaseConnection = nil

local function startAntiTase()
    if antiTaseConnection then
        antiTaseConnection:Disconnect()
        antiTaseConnection = nil
    end

    antiTaseConnection = task.spawn(function()
        local remote = nil
        pcall(function()
            remote = ReplicatedStorage:WaitForChild("GunRemotes", 5):WaitForChild("PlayerTased", 5)
        end)

        while antiTaseEnabled do
            if remote then
                local ok, connections = pcall(getconnections, remote.OnClientEvent)
                if ok then
                    for _, conn in connections do
                        conn:Disable()
                    end
                end
            end
            task.wait(0.5)
        end
    end)
end

local function stopAntiTase()
    antiTaseEnabled = false
    if antiTaseConnection then
        antiTaseConnection:Disconnect()
        antiTaseConnection = nil
    end

    pcall(function()
        local remote = ReplicatedStorage:WaitForChild("GunRemotes", 5):WaitForChild("PlayerTased", 5)
        local ok, connections = pcall(getconnections, remote.OnClientEvent)
        if ok then
            for _, conn in connections do
                conn:Enable()
            end
        end
    end)
end

function setAntiTaseEnabled(enabled)
    antiTaseEnabled = enabled
    if enabled then
        startAntiTase()
    else
        stopAntiTase()
    end
end

-- ============ GUN SWITCHER ============
local gunSwitchConnection = nil
local GunSwitchWeaponNames = {"M9", "Revolver", "MP5", "AK-47", "M4A1", "FAL", "Remington 870", "M700"}

local cycleAllWeaponList = {}
local cycleAllConnections = {}

local function refreshCycleAllList()
    local newList = {}
    local backpack = player:FindFirstChild("Backpack")
    if backpack then
        for _, tool in ipairs(backpack:GetChildren()) do
            if tool:IsA("Tool") and table.find(GunSwitchWeaponNames, tool.Name) then
                table.insert(newList, tool.Name)
            end
        end
    end

    local char = player.Character
    local equipped = char and char:FindFirstChildOfClass("Tool")
    if equipped and table.find(GunSwitchWeaponNames, equipped.Name) and not table.find(newList, equipped.Name) then
        table.insert(newList, equipped.Name)
    end

    cycleAllWeaponList = newList
end

local function disconnectCycleAllConnections()
    for _, conn in ipairs(cycleAllConnections) do
        conn:Disconnect()
    end
    cycleAllConnections = {}
end

local function hookCycleAllContainers(char)
    disconnectCycleAllConnections()

    local backpack = player:FindFirstChild("Backpack")
    if backpack then
        table.insert(cycleAllConnections, backpack.ChildAdded:Connect(function(child)
            if child:IsA("Tool") then refreshCycleAllList() end
        end))
        table.insert(cycleAllConnections, backpack.ChildRemoved:Connect(function(child)
            if child:IsA("Tool") then refreshCycleAllList() end
        end))
    end

    if char then
        table.insert(cycleAllConnections, char.ChildAdded:Connect(function(child)
            if child:IsA("Tool") then refreshCycleAllList() end
        end))
        table.insert(cycleAllConnections, char.ChildRemoved:Connect(function(child)
            if child:IsA("Tool") then refreshCycleAllList() end
        end))
    end

    refreshCycleAllList()
end

hookCycleAllContainers(player.Character)

player.CharacterAdded:Connect(function(char)
    task.wait(0.1)
    hookCycleAllContainers(char)
end)

local function startGunSwitch()
    if gunSwitchConnection then
        pcall(task.cancel, gunSwitchConnection)
        gunSwitchConnection = nil
    end

    gunSwitchConnection = task.spawn(function()
        while Settings.GunSwitchEnabled do
            local char = player.Character
            if not char or not char:FindFirstChild("Humanoid") or char.Humanoid.Health <= 0 then
                task.wait()
                continue
            end

            local humanoid = char.Humanoid

            local weaponList = Settings.GunSwitchCycleAll and cycleAllWeaponList or Settings.GunSwitchList

            if not weaponList or #weaponList == 0 then
                task.wait()
                continue
            end

            for _, weaponName in ipairs(weaponList) do
                if not Settings.GunSwitchEnabled then break end
                local weapon = player.Backpack:FindFirstChild(weaponName)
                if weapon then
                    pcall(function()
                        humanoid:EquipTool(weapon)
                    end)
                end
                task.wait(Settings.GunSwitchDelay)
            end
        end
    end)
end

getgenv().ToggleGunSwitch = function(enabled)
    Settings.GunSwitchEnabled = enabled == true

    if Settings.GunSwitchEnabled then
        startGunSwitch()
    else
        if gunSwitchConnection then
            pcall(task.cancel, gunSwitchConnection)
            gunSwitchConnection = nil
        end
        local char = player.Character
        local humanoid = char and char:FindFirstChildOfClass("Humanoid")
        if humanoid then
            humanoid:UnequipTools()
        end
    end
end

player.CharacterAdded:Connect(function()
    if Settings.GunSwitchEnabled then
        task.wait(0.1)
        startGunSwitch()
    end
end)

-- ============ HITBOX EXPANDER ============
local hitboxModified = {}

local function resetHitbox(hrp)
    if not hrp or not hrp.Parent then return end
    hrp.Size = Vector3.new(2, 2, 1)
    hrp.Transparency = 1
    hrp.CanCollide = false
    hrp.Material = Enum.Material.Plastic
    hrp.Shape = Enum.PartType.Block
end

local function applyHitbox(plr)
    if plr == player then return end
    local char = plr.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    local humanoid = char:FindFirstChildOfClass("Humanoid")
    local isSeated = humanoid and (humanoid.Sit or humanoid.SeatPart ~= nil)

    if isSeated then
        if hitboxModified[hrp] then
            resetHitbox(hrp)
            hitboxModified[hrp] = nil
        end
        return
    end

    if Settings.HitboxTeamCheck and player.Team and plr.Team == player.Team then
        if hitboxModified[hrp] then
            resetHitbox(hrp)
            hitboxModified[hrp] = nil
        end
        return
    end

    local size = Settings.HitboxSize or 1
    hrp.Size = Vector3.new(size, size, size)
    hrp.Transparency = Settings.HitboxTransparency or 0.5
    hrp.CanCollide = false
    hrp.Material = Enum.Material.ForceField
    hrp.Shape = (Settings.HitboxShape == "Ball") and Enum.PartType.Ball or Enum.PartType.Block

    hitboxModified[hrp] = true
end

RunService.Heartbeat:Connect(function()
    if not Settings.HitboxExpanderEnabled then
        for hrp in pairs(hitboxModified) do
            resetHitbox(hrp)
        end
        table.clear(hitboxModified)
        return
    end

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= player and plr.Character then
            applyHitbox(plr)
        end
    end
end)

Players.PlayerRemoving:Connect(function(plr)
    if plr.Character then
        local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
        if hrp then
            hitboxModified[hrp] = nil
        end
    end
end)

local gettingWeapon = false
local OriginalGetWeaponsPosition = nil

local function getWeapon(ToolName)
    if gettingWeapon then return end
    gettingWeapon = true

    local Char = player.Character
    local Root = Char and Char:FindFirstChild("HumanoidRootPart")

    if not (Char and Root) then
        gettingWeapon = false
        return
    end

    if Char:FindFirstChild("ForceField") then
        gettingWeapon = false
        return
    end

    if player.Backpack:FindFirstChild(ToolName) or Char:FindFirstChild(ToolName) then
        gettingWeapon = false
        return
    end

    local Giver
    for _, v in ipairs(workspace:GetDescendants()) do
        if v.Name == "TouchGiver" and v:GetAttribute("ToolName") == ToolName then
            Giver = v:FindFirstChildWhichIsA("BasePart")
            break
        end
    end

    if not Giver then
        gettingWeapon = false
        return
    end

    game:GetService("StarterGui"):SetCore("SendNotification", {
        Title = "Get Weapons",
        Text = "Trying to get " .. ToolName .. "...",
        Duration = 3,
    })

    local OriginalGiverCFrame = Giver.CFrame
    local UndergroundCFrame = OriginalGiverCFrame - Vector3.new(0, 15.5, 0)

    Giver.CanTouch = true
    Giver.CFrame = UndergroundCFrame
    Root.Anchored = true
    Char:PivotTo(UndergroundCFrame + Vector3.new(0, 5, 0))

    task.wait(0.25)
    firetouchinterest(Giver, Root, 0)
    task.wait(0.3)
    firetouchinterest(Giver, Root, 1)

    if Giver and Giver.Parent then
        Giver.CFrame = OriginalGiverCFrame
    end

    local function HasWeapon()
        Char = player.Character
        return player.Backpack:FindFirstChild(ToolName) ~= nil or (Char and Char:FindFirstChild(ToolName) ~= nil)
    end

    local Obtained = false
    local Elapsed = 0
    while Elapsed < 3 do
        if HasWeapon() then
            Obtained = true
            break
        end
        task.wait(0.1)
        Elapsed = Elapsed + 0.1
    end

    if not Obtained then
        Elapsed = 0
        while Elapsed < 2.5 do
            if HasWeapon() then
                Obtained = true
                break
            end
            task.wait(0.1)
            Elapsed = Elapsed + 0.1
        end
    end

    if Obtained then
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = "Get Weapons",
            Text = "Successfully got " .. ToolName .. "!",
            Duration = 3,
        })
    else
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = "Get Weapons",
            Text = "Failed to get " .. ToolName .. ".",
            Duration = 3,
        })
    end

    Root.Anchored = false
    gettingWeapon = false
end

getgenv().GetWeapons = function()
    task.spawn(function()
        local Char = player.Character
        local Root = Char and Char:FindFirstChild("HumanoidRootPart")
        if Root then
            OriginalGetWeaponsPosition = Root.CFrame
        end

        for _, ToolName in ipairs(Settings.GetWeaponsList) do
            getWeapon(ToolName)
        end

        Char = player.Character
        if Char and OriginalGetWeaponsPosition then
            Char:PivotTo(OriginalGetWeaponsPosition)
        end
    end)
end

player.CharacterAdded:Connect(function(Character)
    if not Settings.AutoGetWeapons then return end

    task.spawn(function()
        Character:WaitForChild("HumanoidRootPart", 5)

        local StartTime = tick()
        while Character:FindFirstChild("ForceField") and tick() - StartTime < 10 do
            task.wait(0.25)
        end

        task.wait(0.5)

        if player.Character == Character then
            getgenv().GetWeapons()
        end
    end)
end)

-- ============ INFINITE STAMINA ============
RunService.Heartbeat:Connect(function()
    local char = player.Character
    if not char then return end
    local antiJump = char:FindFirstChild("AntiJump")
    if antiJump then
        antiJump.Disabled = Settings.InfiniteStamina
    end
end)

-- ============ VEHICLE MOD ============
local carContainer = workspace:WaitForChild("CarContainer")
local listcars = {}
local carNameLookup = {}

local function refreshCarList()
    listcars = {}
    carNameLookup = {}
    for _, car in ipairs(carContainer:GetChildren()) do
        local seat = car:FindFirstChild("VehicleSeat", true)
        if seat and car:FindFirstChild("Wheels") and not seat.Occupant then
            table.insert(listcars, car.Name)
            carNameLookup[car.Name] = car
        end
    end
end

local currentCar = nil
local seatConnection = nil

local function getCarFromSeat(seat)
    local model = seat
    local iterations = 0
    while model and model.Parent and model.Parent ~= carContainer do
        model = model.Parent
        iterations += 1
        if iterations > 20 then
            return nil
        end
    end
    if model and model.Parent == carContainer then
        return model
    end
    return nil
end

local function updateCurrentCar(_, seatPart)
    if seatPart and seatPart:IsA("VehicleSeat") then
        currentCar = getCarFromSeat(seatPart)
    else
        currentCar = nil
    end
end

local function hookCharacterSeat(char)
    task.spawn(function()
        local humanoid = char:WaitForChild("Humanoid", 5)
        if not humanoid or not char.Parent then return end

        if seatConnection then
            seatConnection:Disconnect()
            seatConnection = nil
        end

        currentCar = nil
        seatConnection = humanoid.Seated:Connect(updateCurrentCar)
    end)
end

if player.Character then
    hookCharacterSeat(player.Character)
end
player.CharacterAdded:Connect(hookCharacterSeat)

local function findLocalCar()
    return currentCar
end

local function flipCarVertical()
    local car = findLocalCar()
    if not car then return end
    local main = car:FindFirstChild("Body") and car.Body:FindFirstChild("Main")
    if not main then return end
    car.PrimaryPart = main
    local curCF = main.CFrame
    local x, y, z = curCF:ToEulerAnglesYXZ()
    local flipped = CFrame.new(curCF.Position) * CFrame.Angles(x + math.pi, y, z)
    car:PivotTo(flipped)
end

local function teleportCarToMe(carName)
    local car = carNameLookup[carName]
    if not car or not car:IsA("Model") then return false end

    local character = player.Character
    local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
    if not humanoidRootPart then return false end

    local body = car:FindFirstChild("Body")
    local main = body and body:FindFirstChild("Main")
    if not main then return false end

    local vehicleSeat = car:FindFirstChild("VehicleSeat", true)
    if not vehicleSeat then return false end

    local targetPos = humanoidRootPart.Position + Vector3.new(0, 3, 0)
    local curCF = main.CFrame
    local x, y, z = curCF:ToEulerAnglesYXZ()
    local targetCFrame = CFrame.new(targetPos) * CFrame.Angles(x, y, z)

    local partData = {}
    for _, v in ipairs(car:GetDescendants()) do
        if v:IsA("BasePart") then
            table.insert(partData, { part = v, wasAnchored = v.Anchored, wasCanCollide = v.CanCollide })
            v.Anchored = true
            v.CanCollide = false
        end
    end

    car.PrimaryPart = main

    local characterParts = {}
    for _, v in ipairs(character:GetDescendants()) do
        if v:IsA("BasePart") then
            table.insert(characterParts, { part = v, wasCanCollide = v.CanCollide })
            v.CanCollide = false
        end
    end

    local success = false
    for attempt = 1, 20 do
        pcall(function() car:PivotTo(targetCFrame) end)
        task.wait()
        local distance = (main.Position - targetPos).Magnitude
        if distance < 5 then
            success = true
            break
        end
        if attempt % 5 == 0 then
            targetCFrame = CFrame.new(targetPos + Vector3.new(math.random(-2, 2), 0, math.random(-2, 2))) * CFrame.Angles(x, y, z)
        end
    end

    task.spawn(function()
        for attempt = 1, 20 do
            if not character or not character:FindFirstChild("HumanoidRootPart") then break end
            pcall(function() character:PivotTo(vehicleSeat.CFrame + Vector3.new(0, 1, 0)) end)
            task.wait()
            local hrp = character:FindFirstChild("HumanoidRootPart")
            if hrp and (hrp.Position - vehicleSeat.Position).Magnitude < 3 then
                break
            end
        end
    end)

    task.wait(0.2)

    local restoreConnection
    restoreConnection = RunService.RenderStepped:Connect(function()
        restoreConnection:Disconnect()
        for _, data in ipairs(characterParts) do
            if data.part and data.part.Parent then
                data.part.CanCollide = data.wasCanCollide
            end
        end
        for _, data in ipairs(partData) do
            if data.part and data.part.Parent then
                data.part.Anchored = data.wasAnchored
                data.part.CanCollide = data.wasCanCollide
            end
        end
    end)

    return success
end

getgenv().FlipVehicle = function()
    flipCarVertical()
end

getgenv().RefreshCarList = function()
    refreshCarList()
    return listcars
end

getgenv().BringCar = function(carName)
    if carName then
        teleportCarToMe(carName)
    end
end

getgenv().TeleportToCar = function(carName)
    local car = carNameLookup[carName]
    if car then
        local vehicleseat = car:FindFirstChild("VehicleSeat", true)
        if vehicleseat and player.Character then
            player.Character:MoveTo(vehicleseat.Position)
        end
    end
end

-- ============ VEHICLE FLY ============
task.spawn(function()
    local MOVE_STEP = 1
    local TOL = 0.1
    local baseY, targetY, lastSlider = nil, nil, nil
    while true do
        task.wait()
        if not Settings.VehicleFlyEnabled then
            baseY, targetY, lastSlider = nil, nil, nil
            if workspace:FindFirstChild("CarPart") then
                workspace.CarPart:Destroy()
            end
            continue
        end

        local car = findLocalCar()
        if not car then
            if workspace:FindFirstChild("CarPart") then
                workspace.CarPart:Destroy()
            end
            baseY, targetY, lastSlider = nil, nil, nil
            continue
        end

        local main = car:FindFirstChild("Body") and car.Body:FindFirstChild("Main")
        if not main then continue end
        car.PrimaryPart = main
        local curCF = main.CFrame
        local curPos = curCF.Position
        local sliderVal = Settings.VehicleFlyHeight or 0

        if not workspace:FindFirstChild("CarPart") then
            local p = Instance.new("Part")
            p.Size = Vector3.new(100, 1, 100)
            p.Name = "CarPart"
            p.Anchored = true
            p.CanCollide = true
            p.Material = Enum.Material.SmoothPlastic
            p.Color = Color3.fromRGB(100, 100, 100)
            p.Transparency = 1
            p.Parent = workspace
        end

        if not baseY then
            baseY = curPos.Y
            targetY = baseY + sliderVal
            lastSlider = sliderVal
        elseif sliderVal ~= lastSlider then
            targetY = baseY + sliderVal
            lastSlider = sliderVal
        end

        if curPos.Y < targetY - TOL then
            local x, y, z = curCF:ToEulerAnglesYXZ()
            local newY = math.min(curPos.Y + MOVE_STEP, targetY)
            car:PivotTo(CFrame.new(Vector3.new(curPos.X, newY, curPos.Z)) * CFrame.Angles(x, y, z))
        elseif curPos.Y > targetY + TOL then
            local x, y, z = curCF:ToEulerAnglesYXZ()
            local newY = math.max(curPos.Y - MOVE_STEP, targetY)
            car:PivotTo(CFrame.new(Vector3.new(curPos.X, newY, curPos.Z)) * CFrame.Angles(x, y, z))
        end
    end
end)

RunService.Heartbeat:Connect(function()
    pcall(function()
        local carPart = workspace:FindFirstChild("CarPart")
        if not carPart then return end
        local car = findLocalCar()
        if not car or not car:FindFirstChild("Wheels") then return end
        local wheel = car.Wheels:FindFirstChildWhichIsA("BasePart")
        if not wheel then return end
        carPart.Position = Vector3.new(wheel.Position.X, wheel.Position.Y - 1.3, wheel.Position.Z)
    end)
end)

-- ============ VEHICLE SPEED ============
local VehicleTorqueDefault = 5
local VehicleTurnSpeedDefault = 5

RunService.RenderStepped:Connect(function()
    local car = findLocalCar()
    if car then
        local rwd = car:FindFirstChild("RWD")
        local lw = car:FindFirstChild("LW") and car.LW:FindFirstChild("VS")
        local rw = car:FindFirstChild("RW") and car.RW:FindFirstChild("VS")
        local vehicleseat = car:FindFirstChild("Body") and car.Body:FindFirstChild("VehicleSeat")
        if rwd and lw and rw and vehicleseat then
            if Settings.VehicleMaxSpeedEnabled then
                local maxSpeed = Settings.VehicleMaxSpeed or 110
                rwd.MaxSpeed = maxSpeed
                lw.MaxSpeed = maxSpeed
                rw.MaxSpeed = maxSpeed
                vehicleseat.MaxSpeed = maxSpeed

                rwd.Torque = VehicleTorqueDefault
                lw.Torque = VehicleTorqueDefault
                rw.Torque = VehicleTorqueDefault
                vehicleseat.Torque = VehicleTorqueDefault

                rwd.TurnSpeed = VehicleTurnSpeedDefault
                lw.TurnSpeed = VehicleTurnSpeedDefault
                rw.TurnSpeed = VehicleTurnSpeedDefault
                vehicleseat.TurnSpeed = VehicleTurnSpeedDefault
            else
                rwd.TurnSpeed = 1
                lw.TurnSpeed = 1
                rw.TurnSpeed = 1
                vehicleseat.TurnSpeed = 1
            end
        end
    end
end)

-- ============ AUTOSHOOT ============
local ReplicatedStorage = game:GetService("ReplicatedStorage")
pcall(function()
    local gunRemotes = ReplicatedStorage:WaitForChild("GunRemotes", 5)
    if gunRemotes then
        shootRemote = gunRemotes:WaitForChild("ShootEvent", 5)
    end
end)

local AutoShootGunTracers = nil
pcall(function()
    local sharedModules = ReplicatedStorage:WaitForChild("SharedModules", 5)
    local tracersModule = sharedModules and sharedModules:WaitForChild("GunTracers", 5)
    if tracersModule then
        AutoShootGunTracers = require(tracersModule)
    end
end)

local function getEquippedWeapon()
    local char = player.Character
    if not char then return nil end
    for _, child in ipairs(char:GetChildren()) do
        if child:IsA("Tool") then
            return child
        end
    end
    return nil
end

local autoShootParams = RaycastParams.new()
autoShootParams.FilterType = Enum.RaycastFilterType.Exclude
autoShootParams.CollisionGroup = "ClientBullet"

local lastAutoShotByWeapon = {}
AutoShootRaycastInProgress = false

local function updateAmmoLabel(weapon, currentAmmo)
    local home = playerGui:FindFirstChild("Home")
    local hud = home and home:FindFirstChild("hud")
    local bottomRight = hud and hud:FindFirstChild("BottomRightFrame")
    local gunFrame = bottomRight and bottomRight:FindFirstChild("GunFrame")
    if not gunFrame then return end

    local bulletsLabel = gunFrame:FindFirstChild("BulletsLabel")
    if not bulletsLabel then return end

    local behavior = weapon:GetAttribute("Behavior")
    if behavior == "Sniper" then
        local stored = weapon:GetAttribute("StoredAmmo") or 0
        bulletsLabel.Text = currentAmmo .. " | " .. stored
    else
        local maxAmmo = weapon:GetAttribute("MaxAmmo") or currentAmmo
        bulletsLabel.Text = currentAmmo .. "/" .. maxAmmo
    end
end

local function castPelletRay(weapon, origin, aimPoint, spreadRadius)
    local roll = math.random()
    local behavior = weapon:GetAttribute("Behavior")
    if behavior == "Sniper" or behavior == "Shotgun" then
        roll = math.sqrt(roll)
    end

    local range = weapon:GetAttribute("Range") or 1000
    local lookCFrame = CFrame.new(origin, aimPoint)
    local rollAngle = 360 - 720 * math.random()
    local direction = (lookCFrame * CFrame.Angles(0, 0, math.rad(rollAngle)) * CFrame.Angles(0, roll * spreadRadius, 0)).LookVector * range

    AutoShootRaycastInProgress = true
    local result = workspace:Raycast(origin, direction, autoShootParams)
    AutoShootRaycastInProgress = false

    local hitInstance = result and result.Instance or nil
    local hitPosition = result and result.Position or (origin + direction)
    return hitInstance, hitPosition
end

local function performAutoShot(weapon, chosenTarget)
    if not weapon or not shootRemote then return end
    local shotTarget = chosenTarget or currentTarget
    if not shotTarget or not shotTarget.Parent then return end
    local targetHumanoid = shotTarget.Parent:FindFirstChildOfClass("Humanoid")
    if not targetHumanoid or targetHumanoid.Health <= 0 then return end

    local behavior = weapon:GetAttribute("Behavior")
    local reloadSession = weapon:GetAttribute("Local_ReloadSession") or 0
    local currentAmmo = weapon:GetAttribute("Local_CurrentAmmo") or 0

    if reloadSession ~= 0 then return end
    if currentAmmo <= 0 then return end

    local char = player.Character
    local head = char and char:FindFirstChild("Head")
    if not head then return end

    local origin = head.Position
    local range = weapon:GetAttribute("Range") or 1000
    if (shotTarget.Position - origin).Magnitude > range then return end
    autoShootParams.FilterDescendantsInstances = { char }

    local aimPoint = shotTarget.Position
    local toTarget = aimPoint - origin
    if toTarget.Magnitude <= 0 then return end
    local redirected = not chosenTarget and getRedirectedDirection(origin, toTarget.Unit * range) or nil
    if redirected then
        aimPoint = origin + redirected
    end

    local projectileCount = weapon:GetAttribute("ProjectileCount") or 1
    local spreadRadius = weapon:GetAttribute("SpreadRadius") or 0

    local muzzle = weapon:FindFirstChild("Muzzle")
    local muzzlePos = muzzle and muzzle.Position or origin

    local bulletData = {}

    for i = 1, projectileCount do
        local hitInstance, hitPosition = castPelletRay(weapon, origin, aimPoint, spreadRadius)
        table.insert(bulletData, { origin, hitPosition, hitInstance })

        if AutoShootGunTracers then
            pcall(function()
                if behavior == "Sniper" then
                    AutoShootGunTracers.createSniper(muzzlePos, hitPosition)
                elseif behavior == "Taser" then
                    AutoShootGunTracers.createTaser(muzzlePos, hitPosition)
                else
                    AutoShootGunTracers.createBullet(muzzlePos, hitPosition)
                end
            end)
        end
    end

    shootRemote:FireServer(bulletData)

    local newAmmo = currentAmmo - 1
    weapon:SetAttribute("Local_CurrentAmmo", newAmmo)
    updateAmmoLabel(weapon, newAmmo)

    pcall(function()
        local handle = weapon:FindFirstChild("Handle")
        if handle then
            local shootSound = handle:FindFirstChild("ShootSound")
            if shootSound then
                local cloned = shootSound:Clone()
                cloned.Parent = handle
                cloned:Play()
                game:GetService("Debris"):AddItem(cloned, 5)
            end

            local flare = handle:FindFirstChild("Flare")
            if flare then
                flare.Enabled = true
                task.delay(0.05, function()
                    if flare then
                        flare.Enabled = false
                    end
                end)
            end
        end
    end)
end

RunService.Heartbeat:Connect(function()
    if not shootRemote then return end
    if env.DaDaOrbitActive or not Settings.Enabled or not Settings.Autoshoot then return end
    if not currentTarget or not currentTarget.Parent then return end

    local char = player.Character
    local myHumanoid = char and char:FindFirstChildOfClass("Humanoid")
    if not myHumanoid or myHumanoid.Health <= 0 then return end

    local weapon = getEquippedWeapon()
    if not weapon then return end

    local fireRate = weapon:GetAttribute("FireRate") or 0.1
    local weaponAutoFireAttr = weapon:GetAttribute("AutoFire")
    if not weaponAutoFireAttr then
        fireRate = fireRate * 1.5
    end

    if weapon.Name == "Remington 870" then
        fireRate = 0.45  
    end

    local lastShotTime = lastAutoShotByWeapon[weapon.Name] or 0
    if (tick() - lastShotTime) < fireRate then return end
    lastAutoShotByWeapon[weapon.Name] = tick()

    performAutoShot(weapon)
end)

-- ============ KEYBINDS ============
UserInputService.InputBegan:Connect(function(input, processed)
    if processed then return end
    if Settings.FastSwitchKeyCode and input.KeyCode == Settings.FastSwitchKeyCode then
        return
    end
    if Settings.VehicleFlyKeyCode and input.KeyCode == Settings.VehicleFlyKeyCode then
        Settings.VehicleFlyEnabled = not Settings.VehicleFlyEnabled
        return
    end
    if input.KeyCode == Enum.KeyCode.E or input.KeyCode == Enum.KeyCode.LeftControl then
        Settings.Enabled = not Settings.Enabled
        if fovCircle then fovCircle.Visible = Settings.Enabled and Settings.FOVEnabled end
        if not Settings.Enabled then
            currentTarget = nil
            smoothedTargetPosition = nil
        end
    end
end)

player.CharacterAdded:Connect(function()
    camera.CameraType = Enum.CameraType.Custom
    if Settings.ESPEnabled then
        task.wait(0.5)
        updateESP()
    end
end)

-- ============ SKYBOXES ============
local skyboxes = {
    ["Gray Skybox"] = { SkyboxBk = "rbxassetid://154987705", SkyboxDn = "rbxassetid://154987705", SkyboxFt = "rbxassetid://154987705", SkyboxLf = "rbxassetid://154987705", SkyboxRt = "rbxassetid://154987705", SkyboxUp = "rbxassetid://154987705" },
    ["2knw & Donk666 Skybox"] = { SkyboxBk = "rbxassetid://121222457209872", SkyboxDn = "rbxassetid://121222457209872", SkyboxFt = "rbxassetid://121222457209872", SkyboxLf = "rbxassetid://121222457209872", SkyboxRt = "rbxassetid://121222457209872", SkyboxUp = "rbxassetid://121222457209872" },
    ["Snow Skybox"] = { SkyboxBk = "rbxassetid://155657655", SkyboxDn = "rbxassetid://155674246", SkyboxFt = "rbxassetid://155657609", SkyboxLf = "rbxassetid://155657671", SkyboxRt = "rbxassetid://155657619", SkyboxUp = "rbxassetid://155674931" },
    ["Cartoon Skybox"] = { SkyboxBk = "rbxassetid://15114954171", SkyboxDn = "rbxassetid://15114958869", SkyboxFt = "rbxassetid://15114963740", SkyboxLf = "rbxassetid://15114957947", SkyboxRt = "rbxassetid://15114955238", SkyboxUp = "rbxassetid://15114948718" },
    ["Lince Skybox"] = { SkyboxBk = "rbxassetid://102112718813044", SkyboxDn = "rbxassetid://102112718813044", SkyboxFt = "rbxassetid://102112718813044", SkyboxLf = "rbxassetid://102112718813044", SkyboxRt = "rbxassetid://102112718813044", SkyboxUp = "rbxassetid://102112718813044" },
    ["Red Skybox"] = { SkyboxBk = "rbxassetid://401664839", SkyboxDn = "rbxassetid://401664862", SkyboxFt = "rbxassetid://401664960", SkyboxLf = "rbxassetid://401664881", SkyboxRt = "rbxassetid://401664901", SkyboxUp = "rbxassetid://401664936" },
    ["Slam Skybox"] = { SkyboxBk = "rbxassetid://111576755001670", SkyboxDn = "rbxassetid://111576755001670", SkyboxFt = "rbxassetid://111576755001670", SkyboxLf = "rbxassetid://111576755001670", SkyboxRt = "rbxassetid://111576755001670", SkyboxUp = "rbxassetid://111576755001670" },
    ["Green Eyeball Skybox"] = { SkyboxBk = "rbxassetid://113857258921684", SkyboxDn = "rbxassetid://131099902234134", SkyboxFt = "rbxassetid://98342317659302", SkyboxLf = "rbxassetid://130914716725043", SkyboxRt = "rbxassetid://93970360759256", SkyboxUp = "rbxassetid://135000456639127" },
    ["Morioh Skybox"] = { SkyboxBk = "rbxassetid://414118015", SkyboxDn = "rbxassetid://414117901", SkyboxFt = "rbxassetid://414117817", SkyboxLf = "rbxassetid://414118150", SkyboxRt = "rbxassetid://414118255", SkyboxUp = "rbxassetid://414118438" },
    ["Rainy Skybox"] = { SkyboxBk = "rbxassetid://4498828382", SkyboxDn = "rbxassetid://4498828812", SkyboxFt = "rbxassetid://4498829917", SkyboxLf = "rbxassetid://4498830911", SkyboxRt = "rbxassetid://4498830417", SkyboxUp = "rbxassetid://4498831746" },
    ["Rusk1ddski Skybox"] = { SkyboxBk = "rbxassetid://139878758241374", SkyboxDn = "rbxassetid://139878758241374", SkyboxFt = "rbxassetid://139878758241374", SkyboxLf = "rbxassetid://139878758241374", SkyboxRt = "rbxassetid://139878758241374", SkyboxUp = "rbxassetid://139878758241374" }
}

function setSkybox(name)
    if currentSkybox then
        pcall(function()
            if Lighting:FindFirstChild(currentSkybox) then
                Lighting[currentSkybox]:Destroy()
            end
        end)
        currentSkybox = nil
    end
    if name == "None" then return end
    local data = skyboxes[name]
    if not data then return end
    local sky = Instance.new("Sky", Lighting)
    sky.Name = name
    for prop, value in pairs(data) do sky[prop] = value end
    currentSkybox = name
end

-- ============ CUSTOM BULLET COLOR ============
local CustomBulletColorEnabled = false
local CustomBulletColor = Color3.fromRGB(255, 255, 0)

function setCustomBulletColorEnabled(enabled)
    CustomBulletColorEnabled = enabled
end

function setBulletColorRGB(color)
    CustomBulletColor = color
end

local ReplicatedStorage_Tracers = game:GetService("ReplicatedStorage")
local BulletDebris = game:GetService("Debris")
local BulletTweenService = game:GetService("TweenService")
local TaserFadeTween = TweenInfo.new(0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
local SniperFadeTween = TweenInfo.new(2.8, Enum.EasingStyle.Quad, Enum.EasingDirection.In)

pcall(function()
    local sharedModules = ReplicatedStorage_Tracers:WaitForChild("SharedModules", 5)
    if not sharedModules then return end

    local GunTracersModule = sharedModules:WaitForChild("GunTracers", 5)
    if not GunTracersModule then return end

    local GunTracers = require(GunTracersModule)

    function GunTracers.createTaser(p8, p9)
        local dist = (p8 - p9).magnitude
        local mid = (p8 + p9) / 2
        local part = Instance.new("Part")
        part.Name = "RayPart"
        part.Material = Enum.Material.Neon
        part.Anchored = true
        part.Transparency = 0.5
        part.formFactor = Enum.FormFactor.Custom
        part.Size = Vector3.new(0.2, 0.2, dist)
        part.CFrame = CFrame.new(mid, p9)
        part.CanCollide = false
        part.CanQuery = false
        part.CanTouch = false

        if CustomBulletColorEnabled then
            part.Color = CustomBulletColor
        else
            part.BrickColor = BrickColor.new("Cyan")
        end

        BulletDebris:AddItem(part, 2)

        local light = Instance.new("SurfaceLight", part)
        light.Color = CustomBulletColorEnabled and CustomBulletColor or Color3.fromRGB(0, 234, 255)
        light.Range = 7
        light.Face = "Bottom"
        light.Brightness = 5
        light.Angle = 180

        BulletTweenService:Create(part, TaserFadeTween, { Transparency = 1 }):Play()
        BulletTweenService:Create(light, TaserFadeTween, { Brightness = 0 }):Play()

        part.Parent = workspace.CurrentCamera
    end

    function GunTracers.createSniper(p16, p17)
        local dist = (p16 - p17).magnitude
        local mid = (p16 + p17) / 2
        local part = Instance.new("Part")
        part.Name = "RayPart"
        part.Material = Enum.Material.Neon
        part.Anchored = true
        part.Transparency = 0.5
        part.formFactor = Enum.FormFactor.Custom
        part.Size = Vector3.new(0.17, 0.17, dist)
        part.CFrame = CFrame.new(mid, p17)
        part.CanCollide = false
        part.CanQuery = false
        part.CanTouch = false

        if CustomBulletColorEnabled then
            part.Color = CustomBulletColor
        else
            part.BrickColor = BrickColor.new("Medium stone grey")
        end

        BulletDebris:AddItem(part, 4)
        BulletTweenService:Create(part, SniperFadeTween, { Transparency = 1 }):Play()

        part.Parent = workspace.CurrentCamera
    end

    function GunTracers.createBullet(p21, p22)
        local dist = (p21 - p22).magnitude
        local mid = (p21 + p22) / 2
        local part = Instance.new("Part")
        part.Name = "RayPart"
        part.Material = Enum.Material.Neon
        part.Anchored = true
        part.Transparency = 0.5
        part.formFactor = Enum.FormFactor.Custom
        part.Size = Vector3.new(0.1, 0.1, dist)
        part.CFrame = CFrame.new(mid, p22)
        part.CanCollide = false
        part.CanQuery = false
        part.CanTouch = false

        if CustomBulletColorEnabled then
            part.Color = CustomBulletColor
        else
            part.BrickColor = BrickColor.Yellow()
        end

        BulletDebris:AddItem(part, 0.05)

        part.Parent = workspace.CurrentCamera
    end
end)

-- ============ WEAPON MOD (GUN MOD) ============
local ToolPropertiesFolder = nil
pcall(function()
    ToolPropertiesFolder = game:GetService("ReplicatedStorage"):WaitForChild("SharedModules", 5):WaitForChild("ToolProperties", 5)
end)

local gunModNames = {"AK-47", "Remington 870", "M9", "M700", "M4A1", "FAL", "MP5", "Revolver"}

local function applyGunMod(tool)
    if not tool or not tool:IsA("Tool") then return end
    if not table.find(gunModNames, tool.Name) then return end
    if not Settings.GunModEnabled then return end

    tool:SetAttribute("AutoFire", Settings.AutoFire == true)

    if Settings.FastFirerateEnabled then
        local rate = Settings.FireRateValue or 0.01
        tool:SetAttribute("FireRate", rate)

        if ToolPropertiesFolder then
            pcall(function()
                local moduleScript = ToolPropertiesFolder:FindFirstChild(tool.Name)
                if moduleScript then
                    local props = require(moduleScript)
                    props.FireRate = rate
                    props.AutoFire = Settings.AutoFire == true
                end
            end)
        end
    end
end

local function applyGunModToAllTools()
    local char = player.Character
    if char then
        for _, tool in ipairs(char:GetChildren()) do
            applyGunMod(tool)
        end
    end

    local backpack = player:FindFirstChild("Backpack")
    if backpack then
        for _, tool in ipairs(backpack:GetChildren()) do
            applyGunMod(tool)
        end
    end
end

local function hookGunModContainer(container)
    if not container then return end
    container.ChildAdded:Connect(function(child)
        task.wait(0.05)
        applyGunMod(child)
    end)
end

hookGunModContainer(player:FindFirstChild("Backpack"))
if player.Character then
    hookGunModContainer(player.Character)
end

player.CharacterAdded:Connect(function(char)
    hookGunModContainer(char)
    task.wait(0.3)
    applyGunModToAllTools()
end)

getgenv().SetGunModEnabled = function(v)
    Settings.GunModEnabled = v == true
    applyGunModToAllTools()
end

getgenv().SetGunModAutoFire = function(v)
    Settings.AutoFire = v == true
    applyGunModToAllTools()
end

getgenv().SetGunModFastFirerate = function(v)
    Settings.FastFirerateEnabled = v == true
    applyGunModToAllTools()
end

getgenv().SetGunModFireRate = function(v)
    Settings.FireRateValue = v
    if Settings.FastFirerateEnabled then
        applyGunModToAllTools()
    end
end

-- ============ AUTO RELOAD ============
local FuncReloadRemote = nil
pcall(function()
    local gunRemotes = ReplicatedStorage:WaitForChild("GunRemotes", 5)
    if gunRemotes then
        FuncReloadRemote = gunRemotes:WaitForChild("FuncReload", 5)
    end
end)

local autoReloadInProgress = {}

local function performAutoReload(weapon)
    if not weapon or not FuncReloadRemote then return end
    if autoReloadInProgress[weapon] then return end

    local currentReloadSession = weapon:GetAttribute("Local_ReloadSession") or 0
    if currentReloadSession ~= 0 then return end

    local behavior = weapon:GetAttribute("Behavior")
    local storedAmmo = weapon:GetAttribute("StoredAmmo")

    if behavior == "Sniper" and storedAmmo and storedAmmo <= 0 then
        return
    end

    autoReloadInProgress[weapon] = true

    local reloadTime = weapon:GetAttribute("ReloadTime") or 1
    local session = tick()
    weapon:SetAttribute("Local_ReloadSession", session)

    task.spawn(function()
        FuncReloadRemote:InvokeServer()
    end)

    task.delay(reloadTime, function()
        if weapon:GetAttribute("Local_ReloadSession") == session then
            if behavior == "Sniper" then
                local currentAmmo = weapon:GetAttribute("Local_CurrentAmmo") or 0
                local maxAmmo = weapon:GetAttribute("MaxAmmo") or 1
                local stored = weapon:GetAttribute("StoredAmmo") or 0

                if currentAmmo < maxAmmo then
                    weapon:SetAttribute("Local_CurrentAmmo", 1)
                    updateAmmoLabel(weapon, 1)
                end
            else
                local maxAmmo = weapon:GetAttribute("MaxAmmo") or 0
                weapon:SetAttribute("Local_CurrentAmmo", maxAmmo)
                updateAmmoLabel(weapon, maxAmmo)
            end
            weapon:SetAttribute("Local_ReloadSession", 0)
        end
        autoReloadInProgress[weapon] = nil
    end)
end

RunService.Heartbeat:Connect(function()
    if not Settings.AutoReloadEnabled then return end

    local weapon = getEquippedWeapon()
    if not weapon then return end
    if not table.find(gunModNames, weapon.Name) then return end

    local currentAmmo = weapon:GetAttribute("Local_CurrentAmmo") or 0
    local reloadSession = weapon:GetAttribute("Local_ReloadSession") or 0

    if currentAmmo > 0 or reloadSession ~= 0 then return end

    performAutoReload(weapon)
end)

getgenv().SetAutoReloadEnabled = function(v)
    Settings.AutoReloadEnabled = v == true
end

-- ============ WEAPON SKIN ============
local SkinSettings = {
    Enabled = false,
    Color = Color3.fromRGB(255, 255, 255),
    Transparency = 0,
    Material = Enum.Material.SmoothPlastic,
    TextureEnabled = false,
    TextureId = "",
}

local originalPartProps = {}
local skinToolNames = {"AK-47", "Remington 870", "M9", "M700", "M4A1", "FAL", "MP5", "Revolver"}
local excludedPartNames = {"Handle", "Muzzle"}

local materialMap = {
    ForceField = Enum.Material.ForceField,
    SmoothPlastic = Enum.Material.SmoothPlastic,
    DiamondPlate = Enum.Material.DiamondPlate,
    Metal = Enum.Material.Metal,
    Marble = Enum.Material.Marble,
    Neon = Enum.Material.Neon,
}

local TextureMap = {
    Matrix = "rbxassetid://108962544192848",
    ["Blue Void"] = "rbxassetid://127882926538331",
    ["Classic blue White"] = "rbxassetid://80810460581216",
    ["Green and Black"] = "rbxassetid://124882447520456",
    White = "rbxassetid://121082905685777",
    ["Blue sky's with White Guns"] = "rbxassetid://84745365197133",
    ["Water Skin"] = "rbxassetid://119639132290940",
    Aurora = "rbxassetid://124100490232201",
    ["Epic White"] = "rbxassetid://100880863815885",
    ["Pink White"] = "rbxassetid://95856803518597",
    ["Blue Stars"] = "rbxassetid://118405531972534",
}

local function storeOriginalProps(tool)
    for _, part in ipairs(tool:GetDescendants()) do
        if part:IsA("BasePart") and not table.find(excludedPartNames, part.Name) and not originalPartProps[part] then
            originalPartProps[part] = {
                Color = part.Color,
                Material = part.Material,
                Transparency = part.Transparency,
                TextureID = part:IsA("MeshPart") and part.TextureID or nil,
            }
        end
    end
end

local function applyWeaponSkin(tool)
    if not tool or not tool:IsA("Tool") then return end
    if not table.find(skinToolNames, tool.Name) then return end

    storeOriginalProps(tool)

    for _, part in ipairs(tool:GetDescendants()) do
        if part:IsA("BasePart") and not table.find(excludedPartNames, part.Name) then
            if SkinSettings.Enabled then
                part.Color = SkinSettings.Color
                part.Material = SkinSettings.Material
                part.Transparency = SkinSettings.Transparency
            else
                local orig = originalPartProps[part]
                if orig then
                    part.Color = orig.Color
                    part.Material = orig.Material
                    part.Transparency = orig.Transparency
                end
            end

            if part:IsA("MeshPart") then
                if SkinSettings.TextureEnabled and SkinSettings.TextureId ~= "" then
                    part.TextureID = SkinSettings.TextureId
                else
                    local orig = originalPartProps[part]
                    if orig and orig.TextureID then
                        part.TextureID = orig.TextureID
                    end
                end
            end
        end
    end
end

local function applyWeaponSkinToAllTools()
    local char = player.Character
    if char then
        for _, tool in ipairs(char:GetChildren()) do
            applyWeaponSkin(tool)
        end
    end

    local backpack = player:FindFirstChild("Backpack")
    if backpack then
        for _, tool in ipairs(backpack:GetChildren()) do
            applyWeaponSkin(tool)
        end
    end
end

local function hookSkinContainer(container)
    if not container then return end
    container.ChildAdded:Connect(function(child)
        task.wait(0.05)
        applyWeaponSkin(child)
    end)
end

hookSkinContainer(player:FindFirstChild("Backpack"))
if player.Character then
    hookSkinContainer(player.Character)
end

player.CharacterAdded:Connect(function(char)
    hookSkinContainer(char)
    task.wait(0.3)
    applyWeaponSkinToAllTools()
end)

getgenv().SetWeaponColorEnabled = function(v)
    SkinSettings.Enabled = v == true
    applyWeaponSkinToAllTools()
end

getgenv().SetWeaponColorRGB = function(v)
    SkinSettings.Color = v
    if SkinSettings.Enabled then
        applyWeaponSkinToAllTools()
    end
end

getgenv().SetWeaponTransparency = function(v)
    SkinSettings.Transparency = v
    if SkinSettings.Enabled then
        applyWeaponSkinToAllTools()
    end
end

getgenv().SetWeaponMaterial = function(v)
    SkinSettings.Material = materialMap[v] or Enum.Material.SmoothPlastic
    if SkinSettings.Enabled then
        applyWeaponSkinToAllTools()
    end
end

getgenv().SetWeaponTextureEnabled = function(v)
    SkinSettings.TextureEnabled = v == true
    applyWeaponSkinToAllTools()
end

getgenv().SetWeaponTexture = function(v)
    SkinSettings.TextureId = TextureMap[v] or ""
    if SkinSettings.TextureEnabled then
        applyWeaponSkinToAllTools()
    end
end

-- ============ KILL EFFECT FRAME ============
local TweenService = game:GetService("TweenService")

local KillEffectGui = Instance.new("ScreenGui")
KillEffectGui.Name = "KillEffectGui"
KillEffectGui.ResetOnSpawn = false
KillEffectGui.IgnoreGuiInset = true
KillEffectGui.DisplayOrder = 999
KillEffectGui.Parent = player:WaitForChild("PlayerGui")

local KillEffectFrame = Instance.new("Frame")
KillEffectFrame.Name = "KillEffectFrame"
KillEffectFrame.AnchorPoint = Vector2.new(0.5, 0.5)
KillEffectFrame.Position = UDim2.fromScale(0.5, 0.5)
KillEffectFrame.Size = UDim2.fromScale(1, 1)
KillEffectFrame.BackgroundColor3 = Settings.KillEffectColor
KillEffectFrame.BackgroundTransparency = 1
KillEffectFrame.BorderSizePixel = 0
KillEffectFrame.ZIndex = 999
KillEffectFrame.Parent = KillEffectGui

local killEffectSizeConnection
local function autoSizeKillEffectFrame()
    local viewport = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize
    if viewport then
        KillEffectFrame.Size = UDim2.fromOffset(viewport.X, viewport.Y)
    end
end
autoSizeKillEffectFrame()

if workspace.CurrentCamera then
    killEffectSizeConnection = workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(autoSizeKillEffectFrame)
end

workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
    if killEffectSizeConnection then
        killEffectSizeConnection:Disconnect()
    end
    if workspace.CurrentCamera then
        killEffectSizeConnection = workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(autoSizeKillEffectFrame)
        autoSizeKillEffectFrame()
    end
end)

local killEffectPlaying = false

function playKillEffect()
    if not Settings.KillEffectEnabled then return end
    if killEffectPlaying then return end
    killEffectPlaying = true

    KillEffectFrame.BackgroundColor3 = Settings.KillEffectColor
    KillEffectFrame.BackgroundTransparency = 1

    local fadeDuration = Settings.KillEffectFadeDuration or 0.25

    local fadeIn = TweenService:Create(
        KillEffectFrame,
        TweenInfo.new(fadeDuration / 2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
        { BackgroundTransparency = 0.4 }
    )

    local fadeOut = TweenService:Create(
        KillEffectFrame,
        TweenInfo.new(fadeDuration / 2, Enum.EasingStyle.Sine, Enum.EasingDirection.In),
        { BackgroundTransparency = 1 }
    )

    fadeIn:Play()
    fadeIn.Completed:Wait()
    fadeOut:Play()
    fadeOut.Completed:Wait()

    killEffectPlaying = false
end

getgenv().SetKillEffectEnabled = function(v)
    Settings.KillEffectEnabled = v == true
end

getgenv().SetKillEffectColor = function(v)
    Settings.KillEffectColor = v
end

getgenv().SetKillEffectFadeDuration = function(duration)
    Settings.KillEffectFadeDuration = duration
end

getgenv().SetKillLogsEnabled = function(v)
    Settings.KillLogsEnabled = v == true
end

getgenv().SetHitLogsEnabled = function(v)
    Settings.HitLogsEnabled = v == true
end

-- ============ KILL LOGS ============
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local function parseKillFeedEntry(entryName)
    local killerDisplay, killerUser, victimDisplay, weapon =
        entryName:match("^(.-)%s*%(@(.-)%)%s*killed%s+(.-)%s+with%s+(.+)$")
    return killerDisplay, killerUser, victimDisplay, weapon
end

local function onKillFeedEntry(entry)
    if not entry:IsA("IntValue") then return end

    local killerDisplay, killerUser, victimDisplay, weapon = parseKillFeedEntry(entry.Name)
    if not killerDisplay then return end

    if Settings.KillLogsEnabled then
        Library:Notify({
            Title = "Kill Logs",
            Description = killerDisplay .. " killed " .. victimDisplay .. " with " .. weapon,
            Time = 4,
        })
    end

    if killerUser == player.Name then
        task.spawn(playKillEffect)
        playKillSound()
    end
end

local KillFeedFolder = ReplicatedStorage:WaitForChild("Killfeed", 10)
if KillFeedFolder then
    KillFeedFolder.ChildAdded:Connect(onKillFeedEntry)
end

-- ============ NEON DAMAGE CLONES ============
-- Snapshot the entire avatar (including clothes, face, layered clothing and
-- accessories) rather than rebuilding it out of disconnected body parts.
do
    local GhostDebris = game:GetService("Debris")
    local trackers, lastGhost = {}, {}
    local folder = Instance.new("Folder")
    folder.Name = "DaDaDamageGhosts"
    folder.Parent = workspace

    local function makeDamageGhost(char)
        if not Settings.DamageGhostEnabled or not char or not char.Parent then return end
        local now = os.clock()
        if now - (lastGhost[char] or -math.huge) < 0.1 then return end
        lastGhost[char] = now
        local oldArchivable = char.Archivable
        local ok, model = pcall(function()
            char.Archivable = true
            local result = char:Clone()
            char.Archivable = oldArchivable
            return result
        end)
        -- Also restore on a failed clone.
        pcall(function() char.Archivable = oldArchivable end)
        if not ok or not model then return end
        model.Name = "DamageGhost"
        -- Never run code, effects or physics on the local-only snapshot. Keep
        -- visual descendants such as decals, meshes, SurfaceAppearance and clothing.
        for _, item in ipairs(model:GetDescendants()) do
            if item.Parent then
                if item:IsA("LuaSourceContainer") or item:IsA("Tool")
                    or item:IsA("JointInstance") or item:IsA("Constraint")
                    or item:IsA("WeldConstraint") or item:IsA("BodyMover")
                    or item:IsA("Sound") or item:IsA("ParticleEmitter")
                    or item:IsA("Trail") or item:IsA("Beam")
                    or item:IsA("BillboardGui") or item:IsA("SurfaceGui")
                    or item:IsA("Highlight") or item:IsA("ForceField")
                    or item:IsA("SurfaceAppearance") or item:IsA("Shirt") or item:IsA("Pants")
                    or item:IsA("ShirtGraphic") or item:IsA("Decal") or item:IsA("Texture") then
                    item:Destroy()
                elseif item:IsA("BasePart") then
                    item.Anchored = true
                    item.CanCollide = false
                    item.CanTouch = false
                    item.CanQuery = false
                    item.CastShadow = false
                    if item.Name ~= "HumanoidRootPart" and item.Transparency < 0.95 then
                        item.Material = Enum.Material.Neon
                        item.Color = Settings.DamageGhostColor
                        if item:IsA("MeshPart") then item.TextureID = "" end
                        item.Transparency = 1 - (1 - item.Transparency) * 0.65
                    end
                elseif item:IsA("SpecialMesh") then
                    item.TextureId = ""
                    item.VertexColor = Vector3.new(1, 1, 1)
                elseif item:IsA("Humanoid") then
                    item.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
                    item.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
                    item.BreakJointsOnDeath = false
                    item.AutoRotate = false
                    item.Health = item.MaxHealth
                end
            end
        end
        model.Parent = folder
        -- No fade or movement: hold the hit pose, then remove it in one frame.
        GhostDebris:AddItem(model, math.max(0.1, Settings.DamageGhostDuration))
    end
    local function watchPlayer(plr)
        if plr == player or trackers[plr] then return end
        local tracker = {}
        trackers[plr] = tracker
        local function watchCharacter(char)
            if tracker.health then tracker.health:Disconnect(); tracker.health = nil end
            tracker.character = char
            task.spawn(function()
                local hum = char:FindFirstChildOfClass("Humanoid") or char:WaitForChild("Humanoid", 10)
                if not hum or not hum:IsA("Humanoid") or trackers[plr] ~= tracker
                    or tracker.character ~= char or plr.Character ~= char then return end
                local previousHealth = hum.Health
                tracker.health = hum.HealthChanged:Connect(function(health)
                    if health < previousHealth and plr.Character == char then makeDamageGhost(char) end
                    previousHealth = health
                end)
            end)
        end
        tracker.added = plr.CharacterAdded:Connect(watchCharacter)
        tracker.removing = plr.CharacterRemoving:Connect(function(char)
            lastGhost[char] = nil
            if tracker.character == char then
                tracker.character = nil
                if tracker.health then tracker.health:Disconnect(); tracker.health = nil end
            end
        end)
        if plr.Character then watchCharacter(plr.Character) end
    end
    for _, plr in ipairs(Players:GetPlayers()) do watchPlayer(plr) end
    Players.PlayerAdded:Connect(watchPlayer)
    Players.PlayerRemoving:Connect(function(plr)
        local tracker = trackers[plr]
        if not tracker then return end
        if tracker.health then tracker.health:Disconnect() end
        if tracker.added then tracker.added:Disconnect() end
        if tracker.removing then tracker.removing:Disconnect() end
        if tracker.character then lastGhost[tracker.character] = nil end
        trackers[plr] = nil
    end)
end

-- ============ ESP ============
local avatarCache = {}
local function updateESPAvatar(plr, image)
    local entry = avatarCache[plr.UserId]
    if not entry then
        entry = {lastTry = 0, pending = false, ready = false}
        avatarCache[plr.UserId] = entry
    end
    if entry.url then image.Image = entry.url end
    if entry.ready or entry.pending or os.clock() - entry.lastTry < 5 then return end
    entry.pending = true
    entry.lastTry = os.clock()
    task.spawn(function()
        local ok, url, ready = pcall(function()
            return Players:GetUserThumbnailAsync(plr.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size48x48)
        end)
        entry.pending = false
        if ok and type(url) == "string" and url ~= "" then
            entry.url = url
            entry.ready = ready == true
            if image.Parent then image.Image = url end
        end
    end)
end

function applyESP(plr)
    if plr == player then return end
    local char = plr.Character
    if not char then return end
    
    local humanoid = char:FindFirstChildOfClass("Humanoid")
    if not humanoid or humanoid.Health <= 0 then return end
    
    local highlight = char:FindFirstChild("ESPHighlight")
    if Settings.ESPOutlineEnabled or Settings.ESPChamsEnabled then
        if not highlight then
            highlight = Instance.new("Highlight")
            highlight.Name = "ESPHighlight"
            highlight.Parent = char
        end
        if highlight:IsA("Highlight") then
            local color = getESPRoleColor(plr)
            highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            highlight.FillColor = Settings.ESPChamsUseRoleColor and color or Settings.ESPChamsColor
            highlight.OutlineColor = Settings.ESPOutlineUseRoleColor and color or Settings.ESPOutlineColor
            highlight.FillTransparency = Settings.ESPChamsEnabled and 0.5 or 1
            highlight.OutlineTransparency = Settings.ESPOutlineEnabled and 0 or 1
            highlight.Enabled = true
        end
    elseif highlight and highlight:IsA("Highlight") then
        highlight:Destroy()
    end
    
    local head = char:FindFirstChild("Head")
    if head then
        local billboard = head:FindFirstChild("ESPNameTag")
        if not Settings.ESPNamesEnabled then
            if billboard then billboard:Destroy() end
        elseif not billboard then
            billboard = Instance.new("BillboardGui", head)
            billboard.Name = "ESPNameTag"
            billboard.Size = UDim2.new(0, 200, 0, 30)
            billboard.StudsOffset = Vector3.new(0, 2.5, 0)
            billboard.AlwaysOnTop = true
            local label = Instance.new("TextLabel", billboard)
            label.Name = "NameLabel"
            label.BackgroundTransparency = 1
            label.Size = UDim2.new(1, 0, 1, 0)
            label.Text = plr.DisplayName
            label.TextColor3 = Settings.ESPNameUseRoleColor and getESPRoleColor(plr) or Settings.ESPNameColor
            label.Font = Enum.Font.GothamBold
            label.TextSize = Settings.ESPNameTextSize or 10
            label.TextStrokeTransparency = 0
            label.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
        end
        if Settings.ESPNamesEnabled and billboard then
            local label = billboard:FindFirstChild("NameLabel")
            local avatar = billboard:FindFirstChild("ProfilePhoto")
            if label and not avatar then
                avatar = Instance.new("ImageLabel")
                avatar.Name = "ProfilePhoto"
                avatar.BackgroundTransparency = 1
                avatar.Size = UDim2.fromOffset(16, 16)
                avatar.AnchorPoint = Vector2.new(1, 0.5)
                avatar.Parent = billboard
                local corner = Instance.new("UICorner")
                corner.CornerRadius = UDim.new(1, 0)
                corner.Parent = avatar
                local function placeAvatar()
                    avatar.Position = UDim2.new(0.5, -math.ceil(label.TextBounds.X * 0.5) - 4, 0.5, 0)
                end
                label:GetPropertyChangedSignal("TextBounds"):Connect(placeAvatar)
                placeAvatar()
            end
            if avatar then updateESPAvatar(plr, avatar) end
        end
    end
end

function removeESP(plr)
    if plr.Character then
        local highlight = plr.Character:FindFirstChild("ESPHighlight")
        if highlight then highlight:Destroy() end
        local head = plr.Character:FindFirstChild("Head")
        if head then
            local billboard = head:FindFirstChild("ESPNameTag")
            if billboard then billboard:Destroy() end
            local targetBillboard = head:FindFirstChild("ESPTargetNameTag")
            if targetBillboard then targetBillboard:Destroy() end
        end
    end
end

function updateESP()
    if not Settings.ESPEnabled then
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= player then removeESP(plr) end
        end
        return
    end
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= player then applyESP(plr) end
    end
end


Players.PlayerRemoving:Connect(function(plr)
    removeESP(plr)
    removeDrawingESP(plr)
    avatarCache[plr.UserId] = nil
end)

-- The UI must clean up the original Highlight/name tags when ESP is switched off.
env.SetESPEnabled = function(enabled)
    Settings.ESPEnabled = enabled == true
    updateESP()
    if not Settings.ESPEnabled then updateDrawingESP() end
end

-- ============ FOV COLOR SYSTEM ============
local fovRainbowConnection = nil

function setFOVColorRGB(color)
    if fovRainbowConnection then
        fovRainbowConnection:Disconnect()
        fovRainbowConnection = nil
    end
    Settings.FOVColor = color
    if fovCircle and fovCircle:FindFirstChild("UIStroke") then
        fovCircle.UIStroke.Color = color
    end
end

function setFogColorRGB(color)
    Lighting.FogColor = color
end

function setTracerColorRGB(color)
    Settings.TracerColor = color
end

function setESPTargetColorRGB(color)
    Settings.ESPTargetColor = color
end

function setESPTextColor(color)
    Settings.ESPTextColor = color
end

function setESPTargetTextColor(color)
    Settings.ESPTargetTextColor = color
end

-- ============ WEAPON SOUND PACKS ============
local SoundPacks = {
    ["Silenced Shot"] = { ShootSound = 9341262362 },
    ["Bubble Shot"] = { ShootSound = 109244508089412 },
    ["Laser Shot"] = { ShootSound = 109075387966089 },
    ["Dart Gun"] = { ShootSound = 5924183835 },
    ["Energy Shot"] = { ShootSound = 113363294416214 },
    ["Neverlose"] = { ShootSound = 82938206376993 },
}

local CurrentSoundPack = nil
local soundToolNames = {"AK-47", "Remington 870", "M9", "M700", "M4A1", "FAL", "MP5", "Revolver"}

local function applySoundPackToTool(tool)
    if not tool or not tool:IsA("Tool") then return end
    if not table.find(soundToolNames, tool.Name) then return end

    local handle = tool:FindFirstChild("Handle")
    if not handle then return end

    local shootSound = handle:FindFirstChild("ShootSound")
    if not shootSound then return end

    if not CurrentSoundPack then return end

    local packData = SoundPacks[CurrentSoundPack]
    if not packData or not packData.ShootSound then return end

    shootSound.SoundId = "rbxassetid://" .. packData.ShootSound
end

local function applySoundPackToAllTools()
    local char = player.Character
    if char then
        for _, tool in ipairs(char:GetChildren()) do
            if tool:IsA("Tool") then
                applySoundPackToTool(tool)
            end
        end
    end

    local backpack = player:FindFirstChild("Backpack")
    if backpack then
        for _, tool in ipairs(backpack:GetChildren()) do
            if tool:IsA("Tool") then
                applySoundPackToTool(tool)
            end
        end
    end
end

getgenv().SetWeaponSoundPack = function(packName)
    if typeof(packName) == "table" then
        return
    end

    if packName == "None" or not packName then
        CurrentSoundPack = nil
    else
        CurrentSoundPack = packName
    end

    applySoundPackToAllTools()
end

local function hookToolContainer(container)
    if not container then return end
    container.ChildAdded:Connect(function(child)
        if child:IsA("Tool") then
            task.wait()
            applySoundPackToTool(child)
        end
    end)
end

hookToolContainer(player:FindFirstChild("Backpack"))
if player.Character then
    hookToolContainer(player.Character)
end

player.CharacterAdded:Connect(function(char)
    hookToolContainer(char)
    task.wait(0.5)
    applySoundPackToAllTools()
end)

-- ============ HIT & KILL SOUNDS ============
local HitSounds = {
    ["TF2 Hit"] = 137392628136734,
    ["Metal Bat Hit"] = 114303603199822,
    ["Neverlose"] = 82938206376993,
    ["Minecraft Hit 1"] = 135478009117226,
    ["Minecraft Hit 2"] = 4018616850,
    ["MLG Hit"] = 109817519733426,
    ["Fahhh Hit"] = 139259088251978,
    ["Xbox Live Notification"] = 117934611310434,
    ["Rust"] = 1255040462,
    ["Fatality"] = 6534947869,
    ["Skeet"] = 5633695679,
    ["Pick"] = 1347140027,
    ["Creepy Bell"] = 98025615996882,
}

local KillSounds = {
    ["Fahhh"] = 93458245768554,
    ["Epic Kill 1"] = 87039942244697,
    ["Epic Kill 2"] = 75248488088600,
    ["Laugh"] = 87825295777427,
    ["Cat Laughing Meme"] = 133312610824902,
    ["Goofy Laugh"] = 128132519337195,
    ["PVZ Laugh"] = 137716148492089,
    ["CoD Kaboom"] = 7358219350,
    ["You are a Idiot"] = 3200130016,
    ["Creepy Bell"] = 98025615996882,
    ["Vine Boom"] = 140367458608473,
    ["RDR2 Low Honor"] = 126973996863873,
    ["Get Out"] = 138093000712523,
    ["Diahrrea Sound"] = 130990339683290,
    ["Goku Prowler"] = 131169447699141,
    ["iPhone Ding"] = 120612883125769,
    ["Bark Fart"] = 124264573696620,
    ["Enrique"] = 129084748747846,
    ["Fatality 2"] = 97439296876895,
}

local CustomHitSoundEnabled = false
local CustomKillSoundEnabled = false
local CurrentHitSound = nil
local CurrentKillSound = nil

local HitSoundTemplate = Instance.new("Sound")
HitSoundTemplate.Name = "HitSoundTemplate"
HitSoundTemplate.Volume = 1

local KillSoundTemplate = Instance.new("Sound")
KillSoundTemplate.Name = "KillSoundTemplate"
KillSoundTemplate.Volume = 1

local SoundDebris = game:GetService("Debris")

function playHitSound()
    if not CustomHitSoundEnabled or not CurrentHitSound then return end

    local cloned = Instance.new("Sound")
    cloned.Name = "HitSoundClone"
    cloned.SoundId = "rbxassetid://" .. CurrentHitSound
    cloned.Volume = 1
    cloned.Parent = workspace.CurrentCamera
    cloned:Play()

    cloned.Ended:Connect(function()
        cloned:Destroy()
    end)
    SoundDebris:AddItem(cloned, 5)
end

function playKillSound()
    if not CustomKillSoundEnabled or not CurrentKillSound then return end
    KillSoundTemplate.SoundId = "rbxassetid://" .. CurrentKillSound

    local cloned = KillSoundTemplate:Clone()
    cloned.Parent = workspace.CurrentCamera
    cloned:Play()

    cloned.Ended:Connect(function()
        cloned:Destroy()
    end)
    SoundDebris:AddItem(cloned, 5)
end

getgenv().SetCustomHitSoundEnabled = function(v)
    CustomHitSoundEnabled = v == true
end

getgenv().SetCustomKillSoundEnabled = function(v)
    CustomKillSoundEnabled = v == true
end

getgenv().SetHitSound = function(name)
    if typeof(name) == "table" then return end
    CurrentHitSound = HitSounds[name]
end

getgenv().SetKillSound = function(name)
    if typeof(name) == "table" then return end
    CurrentKillSound = KillSounds[name]
end


-- ============ DADA / TOKYO UI ============
;(function()
    local viewport = workspace.CurrentCamera.ViewportSize
    -- Both columns scroll together with a wheel or a vertical content swipe.
    local height = math.max(200, math.min(320, viewport.Y - 44))
    -- More compact, raised above the center; keep the content readable.
    local width = math.max(260, math.min(viewport.X - 32, 425))
    local x = math.max(10, math.floor((viewport.X - width) / 2))
    local y = math.max(25, math.floor((viewport.Y - height) * 0.12))
    local window = Tokyo.NewWindow({title = "Dada / Prison Life", size = UDim2.fromOffset(width, height), position = UDim2.fromOffset(x, y)})

    local function notifyError(err)
        Library:Notify({Title = "DaDa", Description = tostring(err), Time = 4})
    end
    local function set(key, value, setter)
        local ok, err = pcall(function()
            if setter then
                local fn = env[setter]
                assert(type(fn) == "function", "Missing handler: " .. setter)
                fn(value)
            end
            Settings[key] = value
        end)
        if not ok then notifyError(err) end
        return ok
    end
    local toggles = {}
    local function toggle(section, label, key, setter)
        local option
        option = section:AddToggle({text = label, flag = "DaDa_" .. key, state = Settings[key] == true,
            callback = function(value)
                if not set(key, value, setter) then option:SetState(Settings[key] == true, true) end
            end})
        toggles[key] = option
        return option
    end
    local function number(section, label, key, minimum, maximum, fallback, setter, step)
        local option
        option = section:AddSlider({text = label, flag = "DaDa_" .. key,
            min = minimum, max = maximum, value = Settings[key] or fallback,
            increment = step or 1,
            callback = function(value)
                if not set(key, value, setter) then option:SetValue(Settings[key] or fallback, true) end
            end})
    end
    local function choice(section, label, key, values)
        section:AddList({text = label, flag = "DaDa_" .. key, values = values, selected = Settings[key],
            callback = function(value) set(key, value) end})
    end

    -- Independent selected-player mode; survives both players' respawns.
    local orbit = {selected = nil, active = false, mode = nil, angle = 0, lastShot = 0,
        lastPickup = 0, acquiring = false, arrestBusy = false, lastArrest = 0,
        teleportBack = false, returnCFrame = nil, attemptCharacter = nil,
        respawnConnection = nil, generation = 0}
    env.DaDaOrbitActive = false
    local orbitToggle, arrestToggle, orbitStatus
    local arrestHumanoid, oldAutoRotate
    local arrestCollisions = {}
    local function restoreArrestRotation()
        if arrestHumanoid then
            pcall(function() arrestHumanoid.AutoRotate = oldAutoRotate end)
            arrestHumanoid, oldAutoRotate = nil, nil
        end
        for part, wasCollidable in pairs(arrestCollisions) do
            if part.Parent and not Settings.NoclipEnabled then
                pcall(function() part.CanCollide = wasCollidable end)
            end
        end
        table.clear(arrestCollisions)
    end
    local lastOrbitStatus = nil
    local function setOrbitStatus(text)
        if lastOrbitStatus == text then return end
        lastOrbitStatus = text
        if orbitStatus then orbitStatus:SetText("Status: " .. text) end
    end
    local function stopOrbit(message)
        orbit.active, orbit.mode = false, nil
        orbit.generation += 1
        if orbit.respawnConnection then orbit.respawnConnection:Disconnect(); orbit.respawnConnection = nil end
        orbit.attemptCharacter, orbit.returnCFrame = nil, nil
        env.DaDaOrbitActive = false
        restoreArrestRotation()
        if orbitToggle then orbitToggle:SetState(false, true) end
        if arrestToggle then arrestToggle:SetState(false, true) end
        setOrbitStatus(message or "Stopped")
    end
    -- Briefly touch an M9 giver when no gun exists. Always restore the giver,
    -- anchor and previous position, including when the user switches off.
    local function acquireGun()
        if orbit.acquiring or gettingWeapon or os.clock() - orbit.lastPickup < 8 then return end
        orbit.acquiring, gettingWeapon = true, true
        orbit.lastPickup = os.clock()
        task.spawn(function()
            local char = player.Character
            local root = char and char:FindFirstChild("HumanoidRootPart")
            local oldRootCF = root and root.CFrame
            local oldAnchored = root and root.Anchored
            local giver, giverCF, giverTouch
            local touched = false
            local ok, err = pcall(function()
                if orbit.mode ~= "kill" or not root or char:FindFirstChild("ForceField") then return end
                for _, obj in ipairs(workspace:GetDescendants()) do
                    if obj.Name == "TouchGiver" and obj:GetAttribute("ToolName") == "M9" then
                        giver = obj:FindFirstChildWhichIsA("BasePart")
                        if giver then break end
                    end
                end
                if not giver or type(firetouchinterest) ~= "function" then return end
                giverCF, giverTouch = giver.CFrame, giver.CanTouch
                local temporary = giverCF - Vector3.new(0, 15.5, 0)
                giver.CanTouch = true
                giver.CFrame = temporary
                root.Anchored = true
                char:PivotTo(temporary + Vector3.new(0, 5, 0))
                task.wait(0.25)
                if orbit.mode == "kill" and player.Character == char and root.Parent and giver.Parent then
                    firetouchinterest(giver, root, 0)
                    touched = true
                    task.wait(0.3)
                end
            end)
            if touched and root and root.Parent and giver and giver.Parent then
                pcall(firetouchinterest, giver, root, 1)
            end
            if giver and giver.Parent and giverCF then
                pcall(function() giver.CFrame, giver.CanTouch = giverCF, giverTouch end)
            end
            if root and root.Parent then
                pcall(function()
                    root.Anchored = oldAnchored
                    if player.Character == char and oldRootCF then root.CFrame = oldRootCF end
                end)
            end
            if not ok then warn("DaDa orbit: weapon pickup failed: " .. tostring(err)) end
            gettingWeapon, orbit.acquiring = false, false
        end)
    end
    local function gunIn(container)
        if not container then return nil end
        for _, name in ipairs(GunSwitchWeaponNames) do
            local tool = container:FindFirstChild(name)
            if tool and tool:IsA("Tool") then return tool end
        end
        return nil
    end
    RunService.Heartbeat:Connect(function(dt)
        if not orbit.active then return end
        local targetPlayer = orbit.selected
        if not targetPlayer or targetPlayer.Parent ~= Players then
            orbit.selected = nil
            stopOrbit("Player left")
            return
        end
        local char = player.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local root = char and char:FindFirstChild("HumanoidRootPart")
        local targetChar = targetPlayer.Character
        local targetHum = targetChar and targetChar:FindFirstChildOfClass("Humanoid")
        local targetRoot = targetChar and targetChar:FindFirstChild("HumanoidRootPart")
        if not hum or hum.Health <= 0 or not root or not targetHum or targetHum.Health <= 0 or not targetRoot then
            restoreArrestRotation()
            setOrbitStatus("Waiting for respawn")
            return
        end
        if orbit.acquiring or gettingWeapon then
            setOrbitStatus("Getting weapon")
            return
        end
        if orbit.mode == "arrest" then
            if arrestHumanoid ~= hum then
                restoreArrestRotation()
                arrestHumanoid, oldAutoRotate = hum, hum.AutoRotate
            end
            hum.AutoRotate = false
            -- Prevent the floor from pushing the client out of the under-target pose.
            for _, part in ipairs(char:GetDescendants()) do
                if part:IsA("BasePart") then
                    if arrestCollisions[part] == nil then arrestCollisions[part] = part.CanCollide end
                    part.CanCollide = false
                end
            end
            local point = targetRoot.Position - Vector3.new(0, 4, 0)
            -- A perpendicular up vector avoids the lookAt singularity when aiming straight up.
            root.CFrame = CFrame.lookAt(point, targetRoot.Position, Vector3.new(0, 0, 1))
            root.AssemblyLinearVelocity = Vector3.zero
            root.AssemblyAngularVelocity = Vector3.zero
            local remotes = ReplicatedStorage:FindFirstChild("Remotes")
            local remote = remotes and remotes:FindFirstChild("ArrestPlayer")
            if not remote or not remote:IsA("RemoteFunction") then
                setOrbitStatus("ArrestPlayer not found")
                return
            end
            setOrbitStatus("Arresting")
            if not orbit.arrestBusy and os.clock() - orbit.lastArrest >= 0.2 then
                orbit.lastArrest, orbit.arrestBusy = os.clock(), true
                task.spawn(function()
                    -- Same remote and parameters as the existing Auto Arrest.
                    local ok, err = pcall(function()
                        if orbit.active and orbit.mode == "arrest" and orbit.selected == targetPlayer
                            and targetPlayer.Parent == Players and targetPlayer.Character == targetChar
                            and player.Character == char then
                            orbit.attemptCharacter = targetChar
                            remote:InvokeServer(targetPlayer, 1)
                        end
                    end)
                    orbit.arrestBusy = false
                    if not ok then
                        if orbit.attemptCharacter == targetChar then orbit.attemptCharacter = nil end
                        warn("DaDa Orbit Arrest: " .. tostring(err))
                    end
                end)
            end
            return
        end
        restoreArrestRotation()
        orbit.angle = (orbit.angle + math.clamp(dt, 0, 0.1) * 8) % (math.pi * 2)
        local point = targetRoot.Position + Vector3.new(math.cos(orbit.angle) * 7, 0, math.sin(orbit.angle) * 7)
        root.CFrame = CFrame.lookAt(point, targetRoot.Position)
        root.AssemblyLinearVelocity = Vector3.zero
        local weapon = gunIn(char)
        if not weapon then
            weapon = gunIn(player:FindFirstChild("Backpack"))
            if weapon then
                hum:EquipTool(weapon)
            else
                setOrbitStatus("Getting M9")
                acquireGun()
                return
            end
        end
        if weapon.Parent ~= char then return end
        if not shootRemote or not shootRemote.Parent then
            local remotes = ReplicatedStorage:FindFirstChild("GunRemotes")
            shootRemote = remotes and remotes:FindFirstChild("ShootEvent") or nil
        end
        if not shootRemote then setOrbitStatus("ShootEvent not found"); return end
        if (weapon:GetAttribute("Local_CurrentAmmo") or 0) <= 0 then
            setOrbitStatus("Reloading")
            performAutoReload(weapon)
            return
        end
        setOrbitStatus("Running")
        if os.clock() - orbit.lastShot >= 0.08 then
            orbit.lastShot = os.clock()
            performAutoShot(weapon, targetRoot)
        end
    end)

    local aim = window:AddTab("Aim")
    local aim1 = aim:AddSection("Aiming", 1)
    toggle(aim1, "Silent Aim", "Enabled")
    toggle(aim1, "Auto Shoot", "Autoshoot")
    toggle(aim1, "Prediction", "PredictionEnabled")
    number(aim1, "Prediction power", "PredictionStrength", 0, 2, 1, nil, 0.01)
    toggle(aim1, "Auto arrest", "AutoArrestEnabled")
    toggle(aim1, "FOV circle", "FOVEnabled")
    number(aim1, "FOV radius (px)", "FOVRadius", 20, 1000, 100)
    number(aim1, "Range (studs)", "SilentAimRange", 10, 5000, 500)
    local aim2 = aim:AddSection("Target", 2)
    number(aim2, "Hit chance (%)", "HitChance", 0, 100, 100)
    choice(aim2, "Target part", "TargetPart", {"HumanoidRootPart", "Head", "Random"})
    choice(aim2, "Target mode", "AimMode", {"FOV", "Distance"})
    toggle(aim2, "Team check", "TeamCheck")
    toggle(aim2, "Visibility check", "VisibleCheck")
    toggle(aim2, "Friend check", "FriendCheck")
    toggle(aim2, "ForceField check", "ForceFieldCheck")
    local cameraOptions = aim:AddSection("Camera", 2)
    toggle(cameraOptions, "Camera FOV", "CameraFOVEnabled")
    number(cameraOptions, "Camera FOV value", "CameraFOV", 40, 120, 70)

    -- Two columns x three rows, directly inside the Tokyo Orbit tab.
    local orbitTab = window:AddTab("Orbit")
    local rosterSection = orbitTab:AddSection("Players", 1)
    local orbitControls = orbitTab:AddSection("Selected player", 2)
    local selectedLabel = orbitControls:AddText({text = "Target: none"})
    local draw = Tokyo.utility
    local roster, page, pageSize, avatarCache = {}, 1, 6, {}
    local grid = {order = #rosterSection.options + 1, enabled = true, objects = {}}
    grid.objects.holder = draw:Draw("Square", {
        Size = UDim2.new(1, 0, 0, 205), Transparency = 0,
        ZIndex = Tokyo.zindexOrder.window + 19, Parent = rosterSection.objects.optionholder,
    })
    table.insert(rosterSection.options, grid)
    local cells = {}
    local refreshGrid
    local function loadAvatar(plr)
        local id = plr.UserId
        local entry = avatarCache[id]
        if not entry then entry = {nextTry = 0}; avatarCache[id] = entry end
        if entry.data or entry.pending or os.clock() < entry.nextTry then return end
        entry.pending = true
        entry.nextTry = os.clock() + 10
        task.spawn(function()
            local function getBody(url)
                if type(url) ~= "string" or not url:match("^https?://") then return nil end
                local ok, body = pcall(function() return game:HttpGet(url) end)
                if ok and type(body) == "string" and #body > 0 then return body end
                local requestFn = (syn and syn.request) or http_request or request
                if type(requestFn) == "function" then
                    local success, result = pcall(requestFn, {Url = url, Method = "GET"})
                    if success and result and type(result.Body) == "string" then return result.Body end
                end
                return nil
            end
            local function isImage(bytes)
                return type(bytes) == "string" and (bytes:sub(1, 8) == "\137PNG\r\n\26\n" or bytes:sub(1, 2) == "\255\216")
            end
            local ok, url, ready = pcall(function()
                return Players:GetUserThumbnailAsync(id, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
            end)
            local bytes = ok and ready and getBody(url) or nil
            if not isImage(bytes) then
                local endpoint = "https://thumbnails.roblox.com/v1/users/avatar-headshot?userIds=" .. id
                    .. "&size=150x150&format=Png&isCircular=false"
                local json = getBody(endpoint)
                local decodedOk, decoded = pcall(function() return HttpService:JSONDecode(json) end)
                local imageUrl = decodedOk and decoded and decoded.data and decoded.data[1] and decoded.data[1].imageUrl
                bytes = getBody(imageUrl)
            end
            entry.pending = false
            if isImage(bytes) then entry.data = bytes end
            if avatarCache[id] == entry and refreshGrid then refreshGrid() end
        end)
    end
    for i = 1, pageSize do
        local column, row = (i - 1) % 2, math.floor((i - 1) / 2)
        local cell = {}
        cell.box = draw:Draw("Square", {
            Size = UDim2.new(0.5, -3, 0, 59), Position = UDim2.new(column * 0.5, column * 3, 0, row * 61),
            Color = Color3.fromRGB(38, 41, 53), ZIndex = Tokyo.zindexOrder.window + 26,
            Parent = grid.objects.holder,
        })
        cell.avatar = draw:Draw("Image", {
            Size = UDim2.fromOffset(36, 36), Position = UDim2.new(0.5, -18, 0, 2),
            Visible = false, ZIndex = Tokyo.zindexOrder.window + 28, Parent = cell.box,
        })
        cell.placeholder = draw:Draw("Text", {
            Position = UDim2.new(0.5, 0, 0, 5), Text = "?", Size = 16, Font = 2,
            Center = true, Outline = true, Color = Color3.fromRGB(190, 190, 190),
            ZIndex = Tokyo.zindexOrder.window + 28, Parent = cell.box,
        })
        cell.name = draw:Draw("Text", {
            Position = UDim2.new(0, 4, 0, 41), Text = "", Size = 12, Font = 2,
            Center = false, Outline = true, Color = Color3.fromRGB(235, 235, 235),
            ZIndex = Tokyo.zindexOrder.window + 28, Parent = cell.box,
        })
        cell.box.MouseButton1Down:Connect(function()
            local plr = cell.player
            if not plr or plr.Parent ~= Players then return end
            if orbit.active and orbit.selected ~= plr then stopOrbit("Player changed") end
            orbit.selected = plr
            local label = plr.Name
            if #label > 12 then label = label:sub(1, 11) .. "." end
            selectedLabel:SetText("Target: @" .. label)
            setOrbitStatus(orbit.active and "Running" or "Player selected")
            refreshGrid()
        end)
        cells[i] = cell
    end
    local prev = draw:Draw("Square", {Size = UDim2.fromOffset(25, 18), Position = UDim2.new(0, 0, 0, 185),
        Color = Color3.fromRGB(42, 52, 70), ZIndex = Tokyo.zindexOrder.window + 26, Parent = grid.objects.holder})
    local nextPage = draw:Draw("Square", {Size = UDim2.fromOffset(25, 18), Position = UDim2.new(1, -25, 0, 185),
        Color = Color3.fromRGB(42, 52, 70), ZIndex = Tokyo.zindexOrder.window + 26, Parent = grid.objects.holder})
    draw:Draw("Text", {Text = "<", Size = 13, Font = 2, Center = true,
        Position = UDim2.new(0.5, 0, 0, 1), Color = Color3.new(1, 1, 1),
        ZIndex = Tokyo.zindexOrder.window + 27, Parent = prev})
    draw:Draw("Text", {Text = ">", Size = 13, Font = 2, Center = true,
        Position = UDim2.new(0.5, 0, 0, 1), Color = Color3.new(1, 1, 1),
        ZIndex = Tokyo.zindexOrder.window + 27, Parent = nextPage})
    local pageText = draw:Draw("Text", {Text = "1 / 1", Size = 12, Font = 2, Center = true,
        Position = UDim2.new(0.5, 0, 0, 187), Color = Color3.fromRGB(200, 200, 200),
        ZIndex = Tokyo.zindexOrder.window + 27, Parent = grid.objects.holder})
    refreshGrid = function()
        local pages = math.max(1, math.ceil(#roster / pageSize))
        page = math.clamp(page, 1, pages)
        pageText.Text = page .. " / " .. pages
        for i, cell in ipairs(cells) do
            local plr = roster[(page - 1) * pageSize + i]
            cell.player = plr
            cell.box.Visible = plr ~= nil
            if plr then
                cell.box.Color = orbit.selected == plr and Color3.fromRGB(38, 93, 156) or Color3.fromRGB(38, 41, 53)
                -- Account names are unique and ASCII-safe when shortened.
                local label = plr.Name
                cell.name.Text = label
                cell.name.Color = getESPRoleColor(plr)
                local maxWidth = math.max(24, cell.box.AbsoluteSize.X - 6)
                while #label > 1 and cell.name.TextBounds.X > maxWidth do
                    label = label:sub(1, -2)
                    cell.name.Text = label .. "."
                end
                local cached = avatarCache[plr.UserId]
                local data = cached and cached.data
                if data then pcall(function() cell.avatar.Data = data end) end
                cell.avatar.Visible = data ~= nil
                cell.placeholder.Visible = data == nil
                if not data then loadAvatar(plr) end
            end
        end
    end
    prev.MouseButton1Down:Connect(function() page = page - 1; refreshGrid() end)
    nextPage.MouseButton1Down:Connect(function() page = page + 1; refreshGrid() end)
    rosterSection:UpdateOptions()
    orbitTab:UpdateSections()
    local function rebuildRoster(excluded)
        table.clear(roster)
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= player and plr ~= excluded then table.insert(roster, plr) end
        end
        table.sort(roster, function(a, b) return string.lower(a.Name) < string.lower(b.Name) end)
        refreshGrid()
    end
    local function startMode(mode)
        if not orbit.selected or orbit.selected.Parent ~= Players then
            stopOrbit("Select a player first")
            Library:Notify({Title = "DaDa Orbit", Description = "Select a player first", Time = 3})
            return
        end
        -- Capture the local player's position before moving to the target.
        -- Switching modes first disconnects the previous target listener.
        if orbit.active then stopOrbit() end
        restoreArrestRotation()
        local localChar = player.Character
        local localRoot = localChar and localChar:FindFirstChild("HumanoidRootPart")
        if mode == "arrest" and orbit.teleportBack and not localRoot then
            stopOrbit("Your character is not ready")
            return
        end
        orbit.returnCFrame = mode == "arrest" and localRoot and localRoot.CFrame or nil
        orbit.attemptCharacter = nil
        orbit.mode, orbit.active = mode, true
        orbit.generation += 1
        if mode == "arrest" then
            local target = orbit.selected
            local generation = orbit.generation
            orbit.respawnConnection = target.CharacterAdded:Connect(function(newCharacter)
                if not orbit.active or orbit.mode ~= "arrest" or orbit.selected ~= target
                    or orbit.generation ~= generation or not orbit.teleportBack
                    or not orbit.attemptCharacter or orbit.attemptCharacter == newCharacter
                    or not orbit.returnCFrame then return end
                local destination = orbit.returnCFrame
                -- Stop Loop arrest before moving back, so it cannot pull us to the target again.
                stopOrbit("Waiting for target respawn")
                local stoppedGeneration = orbit.generation
                task.spawn(function()
                    local targetRoot = newCharacter:FindFirstChild("HumanoidRootPart")
                        or newCharacter:WaitForChild("HumanoidRootPart", 10)
                    if not targetRoot then setOrbitStatus("Target respawn not ready"); return end
                    task.wait(0.15)
                    if orbit.generation ~= stoppedGeneration or not orbit.teleportBack
                        or target.Parent ~= Players or target.Character ~= newCharacter then return end
                    local char = player.Character
                    local root = char and char:FindFirstChild("HumanoidRootPart")
                    local hum = char and char:FindFirstChildOfClass("Humanoid")
                    if not root or not hum or hum.Health <= 0 then
                        setOrbitStatus("Your character is not ready")
                        return
                    end
                    root.CFrame = destination
                    root.AssemblyLinearVelocity = Vector3.zero
                    root.AssemblyAngularVelocity = Vector3.zero
                    setOrbitStatus("Teleported back")
                end)
            end)
        end
        env.DaDaOrbitActive = true
        orbit.lastShot, orbit.lastPickup, orbit.lastArrest = 0, -math.huge, 0
        if orbitToggle then orbitToggle:SetState(mode == "kill", true) end
        if arrestToggle then arrestToggle:SetState(mode == "arrest", true) end
        setOrbitStatus(mode == "arrest" and "Arresting" or "Running")
    end
    orbitToggle = orbitControls:AddToggle({text = "Loop kill", flag = "DaDa_LoopKill", state = false,
        callback = function(enabled) if enabled then startMode("kill") else stopOrbit() end end})
    arrestToggle = orbitControls:AddToggle({text = "Loop arrest", flag = "DaDa_LoopArrest", state = false,
        callback = function(enabled) if enabled then startMode("arrest") else stopOrbit() end end})
    orbitControls:AddToggle({text = "Teleport back", flag = "DaDa_OrbitTeleportBack", state = false,
        callback = function(enabled)
            orbit.teleportBack = enabled
            -- Enabling during an active arrest cannot recover the original position.
            if enabled and orbit.active and orbit.mode == "arrest" and not orbit.returnCFrame then
                Library:Notify({Title = "DaDa Orbit", Description = "Enable Teleport back before starting Loop arrest", Time = 4})
            end
        end})
    orbitStatus = orbitControls:AddText({text = "Status: Stopped"})
    rebuildRoster()
    Players.PlayerAdded:Connect(function() rebuildRoster() end)
    Players.PlayerRemoving:Connect(function(plr)
        if orbit.selected == plr then
            orbit.selected = nil
            selectedLabel:SetText("Target: none")
            stopOrbit("Player left")
        end
        avatarCache[plr.UserId] = nil
        rebuildRoster(plr)
    end)
    task.spawn(function()
        while true do
            task.wait(1)
            if Tokyo.open and orbitTab.selected then refreshGrid() end
        end
    end)

    local guns = window:AddTab("Guns")
    local guns1 = guns:AddSection("Guns", 1)
    toggle(guns1, "Gun mod", "GunModEnabled", "SetGunModEnabled")
    toggle(guns1, "Auto fire", "AutoFire", "SetGunModAutoFire")
    toggle(guns1, "Fast fire rate", "FastFirerateEnabled", "SetGunModFastFirerate")
    number(guns1, "Fire rate (s)", "FireRateValue", 0.01, 2, 0.01, "SetGunModFireRate", 0.01)
    toggle(guns1, "Auto reload", "AutoReloadEnabled", "SetAutoReloadEnabled")
    -- Teleport to the real giver and confirm the Tool before returning home.
    -- The supplied GetChildren indices can change, so prefer explicit ToolName
    -- attributes when present, and reject an indexed giver with a conflicting name.
    local weaponSpecs = {
        {name = "Mp5", index = 186, nested = false},
        {name = "Remington 870", index = 182, nested = false},
        {name = "Ak47", index = 205, nested = true},
    }
    local restoreWeapons = false
    local weaponPickupBusy = false
    local function normalizedWeapon(name)
        return string.lower(tostring(name or "")):gsub("[^%w]", "")
    end
    local function giverPart(giver)
        if not giver then return nil end
        if giver:IsA("BasePart") then return giver end
        return giver:FindFirstChildWhichIsA("BasePart", true)
    end
    local function findWeaponGiver(spec)
        local wanted = normalizedWeapon(spec.name)
        for _, obj in ipairs(workspace:GetDescendants()) do
            if obj.Name == "TouchGiver" and normalizedWeapon(obj:GetAttribute("ToolName")) == wanted then
                local part = giverPart(obj)
                if part then return part end
            end
        end
        local container = workspace:GetChildren()[spec.index]
        local giver = container and container:FindFirstChild("TouchGiver")
        if giver and spec.nested then giver = giver:FindFirstChild("TouchGiver") end
        if not giver then return nil end
        -- Reject a known mismatch; an unlabeled giver uses the supplied path.
        for _, obj in ipairs({giver, giver.Parent, container}) do
            local toolName = obj and obj:GetAttribute("ToolName")
            if toolName and normalizedWeapon(toolName) ~= wanted then return nil end
        end
        return giverPart(giver)
    end
    local function waitForProtection(char)
        task.wait(0.25) -- allow a newly spawned ForceField to appear
        local forceField = char:FindFirstChildOfClass("ForceField")
        if not forceField then return player.Character == char end
        local signal = Instance.new("BindableEvent")
        local finished = false
        local connection
        local function finish()
            if finished then return end
            finished = true
            if connection then connection:Disconnect() end
            signal:Fire()
        end
        connection = char.ChildRemoved:Connect(function(child)
            if child == forceField then finish() end
        end)
        task.delay(20, finish)
        if not forceField.Parent then finish() end
        if not finished then signal.Event:Wait() end
        signal:Destroy()
        return player.Character == char and not char:FindFirstChildOfClass("ForceField")
    end
    local function hasWeapon(char, name)
        local wanted = normalizedWeapon(name)
        local backpack = player:FindFirstChildOfClass("Backpack")
        local function contains(container)
            if not container then return false end
            for _, item in ipairs(container:GetChildren()) do
                if item:IsA("Tool") and normalizedWeapon(item.Name) == wanted then return true end
            end
            return false
        end
        return contains(backpack) or contains(char)
    end
    local function giveWeapons(char, specs, requireRestore)
        task.spawn(function()
            if not char then notifyError("Character is not ready"); return end
            local root = char:FindFirstChild("HumanoidRootPart") or char:WaitForChild("HumanoidRootPart", 10)
            if not root or player.Character ~= char or not waitForProtection(char) then
                notifyError("Wait for the character and spawn protection to finish")
                return
            end
            if requireRestore and not restoreWeapons then return end
            if weaponPickupBusy or gettingWeapon then
                notifyError("Weapon pickup is busy; try again")
                return
            end
            -- Save before the first teleport. Do not move/anchor the TouchGiver.
            local home = char:GetPivot()
            local wasAnchored = root.Anchored
            local moved = false
            local failures = {}
            weaponPickupBusy, gettingWeapon = true, true
            local function alive()
                local hum = char:FindFirstChildOfClass("Humanoid")
                return player.Character == char and root.Parent ~= nil and hum and hum.Health > 0
            end
            local ok, err = pcall(function()
                for _, spec in ipairs(specs) do
                    if not alive() or (requireRestore and not restoreWeapons) then break end
                    -- Inventory, not an attempt cache: failed/lost guns can be retried.
                    if not hasWeapon(char, spec.name) then
                        local giver = findWeaponGiver(spec)
                        if not giver then
                            table.insert(failures, spec.name .. ": TouchGiver not found")
                        else
                            local elapsed, pulse = 0, 0
                            local touchFn = type(firetouchinterest) == "function" and firetouchinterest or nil
                            root.Anchored = false
                            moved = true
                            while alive() and giver.Parent and elapsed < 8
                                and not hasWeapon(char, spec.name)
                                and not (requireRestore and not restoreWeapons) do
                                -- Move the character onto the giver in its original world position.
                                -- Preserve the pivot/root offset for different avatar rigs.
                                local rootToPivot = root.CFrame:ToObjectSpace(char:GetPivot())
                                char:PivotTo((giver.CFrame + Vector3.new(0, 1, 0)) * rootToPivot)
                                root.AssemblyLinearVelocity = Vector3.zero
                                root.AssemblyAngularVelocity = Vector3.zero
                                -- Physical contact is primary; executor touch support is optional.
                                if touchFn and pulse <= 0 then
                                    pcall(touchFn, root, giver, 0)
                                    local waited = task.wait(0.1)
                                    elapsed = elapsed + (waited or 0.1)
                                    pcall(touchFn, root, giver, 1)
                                    pulse = 0.5
                                end
                                local waited = task.wait(0.1)
                                elapsed = elapsed + (waited or 0.1)
                                pulse = pulse - (waited or 0.1)
                            end
                            if alive() and not hasWeapon(char, spec.name)
                                and not (requireRestore and not restoreWeapons) then
                                table.insert(failures, spec.name .. ": no weapon received (8s timeout or giver removed)")
                            end
                        end
                    end
                end
            end)
            -- Finally: restore even on timeout/error/cancellation, but never teleport a new respawn.
            local restored, restoreError = pcall(function()
                if player.Character == char and root.Parent then
                    if moved then
                        char:PivotTo(home)
                        root.AssemblyLinearVelocity = Vector3.zero
                        root.AssemblyAngularVelocity = Vector3.zero
                    end
                    root.Anchored = wasAnchored
                end
            end)
            -- An error in PivotTo must not leave the old character's anchor state changed.
            pcall(function() if root.Parent then root.Anchored = wasAnchored end end)
            weaponPickupBusy, gettingWeapon = false, false
            if not ok then notifyError("Weapon pickup: " .. tostring(err)) end
            if not restored then notifyError("Return teleport: " .. tostring(restoreError)) end
            if #failures > 0 then notifyError(table.concat(failures, "; ")) end
        end)
    end
    local weaponSection = guns:AddSection("Get weapons", 1)
    for _, spec in ipairs(weaponSpecs) do
        weaponSection:AddButton({text = "Get " .. spec.name,
            callback = function() giveWeapons(player.Character, {spec}, false) end})
    end
    weaponSection:AddButton({text = "Get all three",
        callback = function() giveWeapons(player.Character, weaponSpecs, false) end})
    weaponSection:AddToggle({text = "Restore on respawn", flag = "DaDa_RestoreWeapons", state = false,
        callback = function(enabled)
            restoreWeapons = enabled
            if enabled and player.Character then giveWeapons(player.Character, weaponSpecs, true) end
        end})
    player.CharacterAdded:Connect(function(char)
        if restoreWeapons then giveWeapons(char, weaponSpecs, true) end
    end)

    local guns2 = guns:AddSection("Hitbox", 2)
    toggle(guns2, "Expand hitbox", "HitboxExpanderEnabled")
    toggle(guns2, "Team check", "HitboxTeamCheck")
    number(guns2, "Hitbox size", "HitboxSize", 1, 30, 1, nil, 0.1)
    number(guns2, "Transparency", "HitboxTransparency", 0, 1, 0.5, nil, 0.01)

    -- Compact per-feature settings panel opened by the three dots.
    local advanced = {feature = nil}
    local advZ = Tokyo.zindexOrder.window + 80
    local panel = Tokyo.utility:Draw("Square", {Size = UDim2.fromOffset(192, 104),
        Position = UDim2.new(1, -200, 0, 8), Visible = false,
        Color = Color3.fromRGB(18, 22, 23), ZIndex = advZ, Parent = window.objects.background})
    local panelTitle = Tokyo.utility:Draw("Text", {Text = "ESP settings", Size = 14, Font = 2,
        Position = UDim2.fromOffset(8, 7), Color = Color3.fromRGB(218, 231, 229), ZIndex = advZ + 2, Parent = panel})
    local close = Tokyo.utility:Draw("Square", {Size = UDim2.fromOffset(24, 22), Position = UDim2.new(1, -26, 0, 3),
        Color = Color3.fromRGB(38, 51, 49), ZIndex = advZ + 2, Parent = panel})
    Tokyo.utility:Draw("Text", {Text = "x", Size = 14, Font = 2, Center = true,
        Position = UDim2.new(.5, 0, 0, 2), Color = Color3.new(1,1,1), ZIndex = advZ + 3, Parent = close})
    local roleButton = Tokyo.utility:Draw("Square", {Size = UDim2.new(1, -16, 0, 25), Position = UDim2.fromOffset(8, 33),
        Color = Color3.fromRGB(32, 43, 41), ZIndex = advZ + 2, Parent = panel})
    local roleText = Tokyo.utility:Draw("Text", {Text = "", Size = 13, Font = 2,
        Position = UDim2.fromOffset(6, 5), Color = Color3.new(1,1,1), ZIndex = advZ + 3, Parent = roleButton})
    local colorButton = Tokyo.utility:Draw("Square", {Size = UDim2.new(1, -16, 0, 27), Position = UDim2.fromOffset(8, 66),
        Color = Color3.fromRGB(32, 43, 41), ZIndex = advZ + 2, Parent = panel})
    Tokyo.utility:Draw("Text", {Text = "Custom color", Size = 13, Font = 2,
        Position = UDim2.fromOffset(6, 6), Color = Color3.new(1,1,1), ZIndex = advZ + 3, Parent = colorButton})
    local swatch = Tokyo.utility:Draw("Square", {Size = UDim2.fromOffset(22, 15), Position = UDim2.new(1, -29, 0, 6),
        ZIndex = advZ + 3, Parent = colorButton})
    local picker = {color = Color3.new(1,1,1), trans = 0, open = false}
    local function updateAdvanced()
        local f = advanced.feature
        if not f then return end
        panelTitle.Text = f.title .. " settings"
        roleText.Text = Settings[f.role] and "Role colors: ON" or "Role colors: OFF"
        swatch.Color = Settings[f.color]
    end
    function picker:SetColor(color)
        self.color = color
        local f = advanced.feature
        if f then Settings[f.color], Settings[f.role] = color, false; updateAdvanced() end
    end
    function picker:SetTrans(value) self.trans = value end
    function picker:SetOpen(open)
        self.open = open
        if open then
            if window.colorpicker.selected then window.colorpicker.selected:SetOpen(false) end
            window.colorpicker.selected = self
            self.color = Settings[advanced.feature.color]
            self.text = advanced.feature.title .. " color"
            window.colorpicker.objects.background.Visible = true
            window.colorpicker:Visualize(self.color, self.trans)
        elseif window.colorpicker.selected == self then
            window.colorpicker.selected = nil
            window.colorpicker.objects.background.Visible = false
        end
    end
    function window:CloseAdvanced()
        picker:SetOpen(false)
        panel.Visible = false
        advanced.feature = nil
    end
    close.MouseButton1Down:Connect(function() window:CloseAdvanced() end)
    roleButton.MouseButton1Down:Connect(function()
        local f = advanced.feature
        if f then Settings[f.role] = not Settings[f.role]; updateAdvanced() end
    end)
    colorButton.MouseButton1Down:Connect(function() if advanced.feature then picker:SetOpen(true) end end)
    local function addAdvanced(option, title, roleKey, colorKey)
        local dots = Tokyo.utility:Draw("Square", {Size = UDim2.fromOffset(25, 16),
            Position = UDim2.new(1, -25, 0, 0), Color = Color3.fromRGB(31, 37, 50),
            ZIndex = Tokyo.zindexOrder.window + 55, Parent = option.objects.holder})
        Tokyo.utility:Draw("Text", {Text = "...", Size = 15, Font = 2, Center = true,
            Position = UDim2.new(.5, 0, 0, -2), Color = Color3.fromRGB(220,225,240),
            ZIndex = Tokyo.zindexOrder.window + 56, Parent = dots})
        dots.MouseButton1Down:Connect(function()
            if advanced.feature and advanced.feature.color == colorKey then window:CloseAdvanced(); return end
            window:CloseAdvanced()
            advanced.feature = {title = title, role = roleKey, color = colorKey}
            updateAdvanced()
            panel.Visible = true
        end)
    end

    local visual = window:AddTab("Visuals")
    local visual1 = visual:AddSection("ESP", 1)
    toggle(visual1, "ESP", "ESPEnabled", "SetESPEnabled")
    local namesToggle = toggle(visual1, "Player names + photo", "ESPNamesEnabled")
    addAdvanced(namesToggle, "Names", "ESPNameUseRoleColor", "ESPNameColor")
    local tracersToggle = toggle(visual1, "Tracers", "TracerESPEnabled")
    addAdvanced(tracersToggle, "Tracers", "ESPTracerUseRoleColor", "ESPTracerColor")
    toggle(visual1, "Target only", "TracerTargetOnly")
    toggle(visual1, "Health bar", "ESPHealthEnabled")
    toggle(visual1, "Equipped item", "ESPToolEnabled")
    local visualStyle = visual:AddSection("Highlight", 1)
    local outlineToggle = toggle(visualStyle, "Outline", "ESPOutlineEnabled")
    addAdvanced(outlineToggle, "Outline", "ESPOutlineUseRoleColor", "ESPOutlineColor")
    local chamsToggle = toggle(visualStyle, "Chams", "ESPChamsEnabled")
    addAdvanced(chamsToggle, "Chams", "ESPChamsUseRoleColor", "ESPChamsColor")
    toggle(visualStyle, "Hit effect", "DamageGhostEnabled")
    local world = visual:AddSection("World", 2)
    toggle(world, "Persistent fog", "WorldFogEnabled", "SetWorldFogEnabled")
    world:AddColor({text = "Fog color", flag = "DaDa_WorldFogColor",
        color = Settings.WorldFogColor, callback = function(color) env.SetWorldFogColor(color) end})
    number(world, "Fog range", "WorldFogDistance", 10, 2000, 250, "SetWorldFogDistance", 10)
    toggle(world, "Exposure", "WorldExposureEnabled", "SetWorldExposureEnabled")
    number(world, "Exposure", "WorldExposure", -5, 5, 0, "SetWorldExposure", 0.1)
    local hitSettings = visual:AddSection("Hit effect", 2)
    number(hitSettings, "Clone time (s)", "DamageGhostDuration", 0.2, 5, 1.2, nil, 0.1)
    hitSettings:AddColor({text = "Clone color", flag = "DaDa_DamageGhostColor",
        color = Settings.DamageGhostColor, callback = function(color) Settings.DamageGhostColor = color end})
    toggle(hitSettings, "Kill effect", "KillEffectEnabled", "SetKillEffectEnabled")
    toggle(hitSettings, "Hit logs", "HitLogsEnabled", "SetHitLogsEnabled")
    toggle(hitSettings, "Kill logs", "KillLogsEnabled", "SetKillLogsEnabled")
    local boxOptions = visual:AddSection("Box settings", 1)
    local boxesToggle = toggle(boxOptions, "Player boxes", "ESPBoxesEnabled")
    addAdvanced(boxesToggle, "Boxes", "ESPBoxUseRoleColor", "ESPBoxColor")
    toggle(boxOptions, "Box fill", "ESPBoxFillEnabled")
    choice(boxOptions, "Box style", "ESPBoxStyle", {"Full", "Corners"})
    toggle(boxOptions, "Use role colors", "ESPBoxUseRoleColor")
    boxOptions:AddColor({text = "Box color", flag = "DaDa_ESPBoxColor",
        color = Settings.ESPBoxColor, callback = function(color) Settings.ESPBoxColor = color end})

    local colors = window:AddTab("Colors")
    local roleColors1 = colors:AddSection("Role colors", 1)
    local roleColors2 = colors:AddSection("Other roles", 2)
    local function roleColor(section, label, role)
        section:AddColor({text = label, flag = "DaDa_RoleColor_" .. role,
            color = Settings.ESPRoleColors[role],
            callback = function(color) Settings.ESPRoleColors[role] = color end})
    end
    roleColor(roleColors1, "Inmates", "Inmates")
    roleColor(roleColors1, "Guards", "Guards")
    roleColor(roleColors2, "Criminals", "Criminals")
    roleColor(roleColors2, "Other / neutral", "Neutral")
    local character = window:AddTab("Player")
    local character1 = character:AddSection("Movement", 1)
    toggle(character1, "Noclip", "NoclipEnabled", "SetNoclipEnabled")
    toggle(character1, "CFrame speed", "CFrameSpeedEnabled")
    number(character1, "Extra speed", "CFrameSpeed", 0, 100, 16)
    toggle(character1, "CFrame jump", "CFrameJumpEnabled")
    number(character1, "Jump boost", "CFrameJumpBoost", 0, 120, 35)
    toggle(character1, "Infinite jump", "InfiniteJumpEnabled", "SetInfiniteJumpEnabled")
    local character2 = character:AddSection("Other", 2)
    toggle(character2, "Infinite stamina", "InfiniteStamina")
    toggle(character2, "Anti-sit", "AntiSitEnabled", "SetAntiSitEnabled")
    toggle(character2, "Invisibility", "InvisibleEnabled", "SetInvisibleEnabled")
    toggle(character2, "Reveal invisible", "AntiInvisibleEnabled", "SetAntiInvisibleEnabled")
    number(character2, "Spin speed", "SpinbotSpeed", 0, 100, 0)

    local menu = window:AddTab("Menu")
    local about = menu:AddSection("Dada / Controls", 1)
    about:AddText({text = "RightShift: menu"})
    about:AddText({text = "E / Ctrl: Silent Aim"})
    about:AddText({text = "DaDa button: menu"})
    about:AddText({text = "Wheel / swipe: scroll"})
    about:AddText({text = "Reset: rejoin game"})
    about:AddButton({text = "Close menu", callback = function() Tokyo:SetOpen(false) end})
    local notes = menu:AddSection("Info", 2)
    notes:AddText({text = "Executor required"})
    notes:AddText({text = "Studio unsupported"})
    notes:AddText({text = "ShootEvent hook active"})
    aim:Select()

    -- A separate native button remains usable while the Drawing menu is closed.
    local quickGui = Instance.new("ScreenGui")
    quickGui.Name = "DaDaTokyoQuickToggle"
    quickGui.ResetOnSpawn = false
    quickGui.DisplayOrder = 10000
    quickGui.Parent = game:GetService("CoreGui")
    local quick = Instance.new("TextButton")
    quick.Name = "Toggle"
    quick.Size = UDim2.fromOffset(62, 30)
    quick.Position = UDim2.fromOffset(5, 5)
    quick.BackgroundColor3 = Color3.fromRGB(28, 43, 42)
    quick.TextColor3 = Color3.new(1, 1, 1)
    quick.Font = Enum.Font.GothamBold
    quick.TextSize = 13
    quick.Text = "Dada"
    quick.Parent = quickGui
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 7)
    corner.Parent = quick
    local function toggleWindow() Tokyo:SetOpen(not Tokyo.open) end
    env.DaDaToggle = toggleWindow
    quick.Activated:Connect(toggleWindow)

    task.spawn(function()
        while quickGui.Parent do
            -- The original E/Ctrl hotkey changes Settings.Enabled outside the UI.
            for key, option in pairs(toggles) do
                local value = Settings[key] == true
                if option.state ~= value then option:SetState(value, true) end
            end
            quick.Text = Tokyo.open and "Dada −" or "Dada +"
            task.wait(0.25)
        end
    end)
    Library:Notify({Title = "DaDa", Description = "Dada menu loaded. Silent Aim is off.", Time = 4})
end)()
