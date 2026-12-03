--=============================================================
--  UI PERSONALIZADA - Optimizada para Delta Executor
--=============================================================
local CoreGui = game:GetService("CoreGui")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

-- Detectar contenedor correcto (Delta usa CoreGui generalmente)
local success, _ = pcall(function()
    return CoreGui:GetChildren()
end)
local ParentGui = success and CoreGui or game.Players.LocalPlayer:WaitForChild("PlayerGui")

--=============================================================
--  CONFIGURACIÓN DE COLORES (edítalos a tu gusto)
--=============================================================
local Theme = {
    Background   = Color3.fromRGB(20, 20, 28),
    Secondary    = Color3.fromRGB(30, 30, 42),
    Accent       = Color3.fromRGB(120, 80, 255),
    AccentHover  = Color3.fromRGB(150, 110, 255),
    Text         = Color3.fromRGB(240, 240, 245),
    SubText      = Color3.fromRGB(160, 160, 175),
    ToggleOn     = Color3.fromRGB(80, 220, 140),
    ToggleOff    = Color3.fromRGB(60, 60, 75),
    Stroke       = Color3.fromRGB(50, 50, 65),
}

--=============================================================
--  FUNCIONES AUXILIARES
--=============================================================
local function Create(className, props)
    local obj = Instance.new(className)
    for k, v in pairs(props) do
        obj[k] = v
    end
    return obj
end

local function AddCorner(parent, radius)
    Create("UICorner", { CornerRadius = UDim.new(0, radius or 8), Parent = parent })
end

local function AddStroke(parent, color, thickness)
    Create("UIStroke", {
        Color = color or Theme.Stroke,
        Thickness = thickness or 1,
        Parent = parent
    })
end

-- Efecto hover suave
local function AddHover(button, normalColor, hoverColor)
    button.MouseEnter:Connect(function()
        TweenService:Create(button, TweenInfo.new(0.15), { BackgroundColor3 = hoverColor }):Play()
    end)
    button.MouseLeave:Connect(function()
        TweenService:Create(button, TweenInfo.new(0.15), { BackgroundColor3 = normalColor }):Play()
    end)
end

--=============================================================
--  VENTANA PRINCIPAL
--=============================================================
local ScreenGui = Create("ScreenGui", {
    Name = "MiUI_Delta",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    Parent = ParentGui
})

local Main = Create("Frame", {
    Name = "Main",
    Size = UDim2.new(0, 480, 0, 340),
    Position = UDim2.new(0.5, -240, 0.5, -170),
    BackgroundColor3 = Theme.Background,
    BorderSizePixel = 0,
    Active = true,
    Parent = ScreenGui
})
AddCorner(Main, 10)
AddStroke(Main, Theme.Stroke, 1)

-- Barra superior (título + drag)
local TopBar = Create("Frame", {
    Name = "TopBar",
    Size = UDim2.new(1, 0, 0, 38),
    BackgroundColor3 = Theme.Secondary,
    BorderSizePixel = 0,
    Parent = Main
})
AddCorner(TopBar, 10)

-- Título
Create("TextLabel", {
    Size = UDim2.new(1, -100, 1, 0),
    Position = UDim2.new(0, 14, 0, 0),
    BackgroundTransparency = 1,
    Text = "  ⚡ Mi Script Hub",
    TextColor3 = Theme.Text,
    Font = Enum.Font.GothamBold,
    TextSize = 15,
    TextXAlignment = Enum.TextXAlignment.Left,
    Parent = TopBar
})

-- Botón minimizar
local MinBtn = Create("TextButton", {
    Size = UDim2.new(0, 28, 0, 28),
    Position = UDim2.new(1, -66, 0, 5),
    BackgroundColor3 = Theme.Accent,
    Text = "—",
    TextColor3 = Theme.Text,
    Font = Enum.Font.GothamBold,
    TextSize = 16,
    AutoButtonColor = false,
    Parent = TopBar
})
AddCorner(MinBtn, 6)
AddHover(MinBtn, Theme.Accent, Theme.AccentHover)

-- Botón cerrar
local CloseBtn = Create("TextButton", {
    Size = UDim2.new(0, 28, 0, 28),
    Position = UDim2.new(1, -34, 0, 5),
    BackgroundColor3 = Color3.fromRGB(220, 70, 90),
    Text = "✕",
    TextColor3 = Theme.Text,
    Font = Enum.Font.GothamBold,
    TextSize = 14,
    AutoButtonColor = false,
    Parent = TopBar
})
AddCorner(CloseBtn, 6)
AddHover(CloseBtn, Color3.fromRGB(220, 70, 90), Color3.fromRGB(255, 100, 120))

CloseBtn.MouseButton1Click:Connect(function()
    ScreenGui:Destroy()
end)

--=============================================================
--  SISTEMA DE DRAG (mover ventana)
--=============================================================
local dragging, dragStart, startPos

TopBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 
       or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = Main.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement 
       or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        Main.Position = UDim2.new(
            startPos.X.Scale, startPos.X.Offset + delta.X,
            startPos.Y.Scale, startPos.Y.Offset + delta.Y
        )
    end
end)

--=============================================================
--  SISTEMA DE PESTAÑAS
--=============================================================
local TabBar = Create("Frame", {
    Size = UDim2.new(0, 130, 1, -48),
    Position = UDim2.new(0, 10, 0, 48),
    BackgroundColor3 = Theme.Secondary,
    BorderSizePixel = 0,
    Parent = Main
})
AddCorner(TabBar, 8)

local ContentArea = Create("Frame", {
    Size = UDim2.new(1, -160, 1, -58),
    Position = UDim2.new(0, 150, 0, 48),
    BackgroundColor3 = Theme.Secondary,
    BorderSizePixel = 0,
    Parent = Main
})
AddCorner(ContentArea, 8)

-- Contenedor de pestañas con scroll
local TabScroll = Create("ScrollingFrame", {
    Size = UDim2.new(1, 0, 1, 0),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 3,
    ScrollBarImageColor3 = Theme.Accent,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    Parent = TabBar
})

-- Contenedor de contenido
local Pages = {}
local ActivePage = nil

local function CreateTab(tabName, icon)
    -- Botón de pestaña
    local TabBtn = Create("TextButton", {
        Size = UDim2.new(1, -10, 0, 34),
        Position = UDim2.new(0, 5, 0, #TabBar:GetChildren() * 0 + 5),
        BackgroundColor3 = Theme.Background,
        Text = "  " .. (icon or "•") .. "  " .. tabName,
        TextColor3 = Theme.SubText,
        Font = Enum.Font.GothamMedium,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
        AutoButtonColor = false,
        Parent = TabScroll
    })
    AddCorner(TabBtn, 6)

    -- Contar botones existentes para posicionar
    local count = 0
    for _, c in ipairs(TabScroll:GetChildren()) do
        if c:IsA("TextButton") and c ~= TabBtn then count += 1 end
    end
    TabBtn.Position = UDim2.new(0, 5, 0, 5 + count * 38)
    TabScroll.CanvasSize = UDim2.new(0, 0, 0, 10 + (count + 1) * 38)

    -- Página de contenido
    local Page = Create("ScrollingFrame", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = Theme.Accent,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        Visible = false,
        Parent = ContentArea
    })
    Pages[tabName] = Page

    local ListLayout = Create("UIListLayout", {
        Padding = UDim.new(0, 8),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = Page
    })
    Create("UIPadding", {
        PaddingTop = UDim.new(0, 10),
        PaddingLeft = UDim.new(0, 10),
        PaddingRight = UDim.new(0, 10),
        Parent = Page
    })

    TabBtn.MouseButton1Click:Connect(function()
        -- Desactivar todos
        for _, p in pairs(Pages) do p.Visible = false end
        for _, t in ipairs(TabScroll:GetChildren()) do
            if t:IsA("TextButton") then
                t.BackgroundColor3 = Theme.Background
                t.TextColor3 = Theme.SubText
            end
        end
        -- Activar este
        Page.Visible = true
        TabBtn.BackgroundColor3 = Theme.Accent
        TabBtn.TextColor3 = Theme.Text
        ActivePage = tabName
    end)

    -- Activar primera pestaña automáticamente
    if not ActivePage then
        ActivePage = tabName
        Page.Visible = true
        TabBtn.BackgroundColor3 = Theme.Accent
        TabBtn.TextColor3 = Theme.Text
    end

    -- Devolver API para añadir elementos
    local TabAPI = {}
    
    TabAPI.AddButton = function(text, callback)
        local Btn = Create("TextButton", {
            Size = UDim2.new(1, -4, 0, 32),
            BackgroundColor3 = Theme.Background,
            Text = text,
            TextColor3 = Theme.Text,
            Font = Enum.Font.GothamMedium,
            TextSize = 13,
            AutoButtonColor = false,
            Parent = Page
        })
        AddCorner(Btn, 6)
        Btn.MouseEnter:Connect(function()
            TweenService:Create(Btn, TweenInfo.new(0.15), { BackgroundColor3 = Theme.Accent }):Play()
        end)
        Btn.MouseLeave:Connect(function()
            TweenService:Create(Btn, TweenInfo.new(0.15), { BackgroundColor3 = Theme.Background }):Play()
        end)
        Btn.MouseButton1Click:Connect(callback or function() end)
        return Btn
    end

    TabAPI.AddToggle = function(text, default, callback)
        local enabled = default or false
        local Frame = Create("Frame", {
            Size = UDim2.new(1, -4, 0, 34),
            BackgroundColor3 = Theme.Background,
            Parent = Page
        })
        AddCorner(Frame, 6)
        Create("TextLabel", {
            Size = UDim2.new(1, -60, 1, 0),
            Position = UDim2.new(0, 12, 0, 0),
            BackgroundTransparency = 1,
            Text = text,
            TextColor3 = Theme.Text,
            Font = Enum.Font.GothamMedium,
            TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = Frame
        })
        local ToggleBtn = Create("Frame", {
            Size = UDim2.new(0, 38, 0, 20),
            Position = UDim2.new(1, -50, 0.5, -10),
            BackgroundColor3 = enabled and Theme.ToggleOn or Theme.ToggleOff,
            Parent = Frame
        })
        AddCorner(ToggleBtn, 10)
        local Knob = Create("Frame", {
            Size = UDim2.new(0, 16, 0, 16),
            Position = enabled and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 2, 0.5, -8),
            BackgroundColor3 = Theme.Text,
            Parent = ToggleBtn
        })
        AddCorner(Knob, 8)

        local ClickArea = Create("TextButton", {
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            Text = "",
            Parent = Frame
        })

        ClickArea.MouseButton1Click:Connect(function()
            enabled = not enabled
            TweenService:Create(ToggleBtn, TweenInfo.new(0.2), {
                BackgroundColor3 = enabled and Theme.ToggleOn or Theme.ToggleOff
            }):Play()
            TweenService:Create(Knob, TweenInfo.new(0.2), {
                Position = enabled and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 2, 0.5, -8)
            }):Play()
            if callback then callback(enabled) end
        end)
        return Frame
    end

    TabAPI.AddLabel = function(text)
        local Lbl = Create("TextLabel", {
            Size = UDim2.new(1, -4, 0, 24),
            BackgroundTransparency = 1,
            Text = text,
            TextColor3 = Theme.SubText,
            Font = Enum.Font.Gotham,
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = Page
        })
        return Lbl
    end

    TabAPI.AddSlider = function(text, min, max, default, callback)
        local value = default or min
        local Frame = Create("Frame", {
            Size = UDim2.new(1, -4, 0, 52),
            BackgroundColor3 = Theme.Background,
            Parent = Page
        })
        AddCorner(Frame, 6)
        Create("TextLabel", {
            Size = UDim2.new(1, -20, 0, 20),
            Position = UDim2.new(0, 12, 0, 6),
            BackgroundTransparency = 1,
            Text = text .. ": " .. value,
            TextColor3 = Theme.Text,
            Font = Enum.Font.GothamMedium,
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = Frame
        }).Name = "Title"

        local BarBg = Create("Frame", {
            Size = UDim2.new(1, -24, 0, 6),
            Position = UDim2.new(0, 12, 0, 34),
            BackgroundColor3 = Theme.ToggleOff,
            Parent = Frame
        })
        AddCorner(BarBg, 3)

        local Fill = Create("Frame", {
            Size = UDim2.new((value - min) / (max - min), 0, 1, 0),
            BackgroundColor3 = Theme.Accent,
            Parent = BarBg
        })
        AddCorner(Fill, 3)

        local DragBtn = Create("TextButton", {
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            Text = "",
            Parent = BarBg
        })

        local dragging2 = false
        DragBtn.MouseButton1Down:Connect(function() dragging2 = true end)
        UserInputService.InputEnded:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1 then dragging2 = false end
        end)
        UserInputService.InputChanged:Connect(function(i)
            if dragging2 and i.UserInputType == Enum.UserInputType.MouseMovement then
                local rel = math.clamp((i.Position.X - BarBg.AbsolutePosition.X) / BarBg.AbsoluteSize.X, 0, 1)
                value = math.floor(min + (max - min) * rel + 0.5)
                Fill.Size = UDim2.new(rel, 0, 1, 0)
                Frame.Title.Text = text .. ": " .. value
                if callback then callback(value) end
            end
        end)
        return Frame
    end

    return TabAPI
end

--=============================================================
--  CREAR TUS PESTAÑAS Y FUNCIONES
--=============================================================
local TabPrincipal = CreateTab("Principal", "🏠")
local TabAjustes   = CreateTab("Ajustes", "⚙️")

-- --- Pestaña Principal ---
TabPrincipal.AddLabel("Funciones principales del script")

TabPrincipal.AddButton("▶ Ejecutar Script", function()
    print("Script ejecutado!")
    -- Aquí va tu código
end)

TabPrincipal.AddButton("🛑 Detener Todo", function()
    print("Detenido")
end)

TabPrincipal.AddToggle("AutoFarm", false, function(state)
    print("AutoFarm:", state)
    -- Aquí activas/desactivas la función
end)

TabPrincipal.AddToggle("ESP", false, function(state)
    print("ESP:", state)
end)

TabPrincipal.AddSlider("Velocidad", 1, 100, 16, function(val)
    print("Velocidad:", val)
end)

-- --- Pestaña Ajustes ---
TabAjustes.AddLabel("Configuración de la UI")

TabAjustes.AddToggle("Modo Oscuro", true, function(state)
    print("Modo oscuro:", state)
end)

TabAjustes.AddButton("🔄 Reiniciar UI", function()
    ScreenGui:Destroy()
    -- Opcional: volver a cargar el script
end)

TabAjustes.AddButton("❌ Cerrar UI", function()
    ScreenGui:Destroy()
end)

print("✅ UI cargada correctamente")
