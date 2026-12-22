-- ROLE A AURA
-- NORTHERN LIGHTS UPDATE

assert(not game:GetService("RunService"):IsRunning(),
    "Stop Play first")

local F=game.StarterPlayer.StarterPlayerScripts
local U,H,G=F.Stars,F.GardenSettings,game.ServerScriptService.Game

local u,h,g=U.Source,H.Source,G.Source
local garden=workspace.Skygarden
local L=game.Lighting

assert(not workspace:FindFirstChild("PolarGarden"),
    "Already installed")

assert(
    u:find("local%s+duration%s*=%s*8%s*%+")
    and g:find("TrialEnd")
    and u:find("TrailHUD"),
    "Install Nova 100 and Sky Trials first"
)

local function sub(s,p,x)
    local y,n=s:gsub(p,function()
        return x
    end,1)

    assert(n==1,"Version mismatch at "..p)
    return y
end

local function between(s,a,b,x)
    local i,j=s:find(a)
    assert(i,"Missing "..a)

    local k=assert(s:find(b,j+1),"Missing "..b)

    return s:sub(1,i-1)..x.."\n"..s:sub(k)
end

-- SAVE CINEMATIC SETTINGS

g=sub(g,"if%s+ok%s+and%s+v%s+then",[[

if ok and v then
    d.mode=v.mode
    d.day=v.day
    d.stars=v.stars

]])

g=sub(g,"d%.ready%s*=%s*true",[[

d.ready=true
p:SetAttribute("Film",d.mode or 1)

]])

g=sub(g,
"local%s+data%s*=%s*{%s*count%s*=%s*d%.count%s*,",
[[

local data={
    count=d.count,
    mode=d.mode,
    day=d.day,
    stars=d.stars,

]])

g=sub(g,
"if%s+action%s*==%s*[\"']sync[\"']%s+then",
[[

if action=="film" then

    if id==1 or id==2 or id==3 then
        d.mode=id
        p:SetAttribute("Film",id)
    end

    return
end

if action=="sync" then

]])

-- DAILY STAR HUNT

g..=[==[

local sites=workspace:WaitForChild(
    "PolarGarden"
):WaitForChild("Stars")

local function hunt(p,d,day,now)

    if d.day~=day then
        d.day=day
        d.stars=""
    end

    local s=d.stars or ""

    local c=p.Character

    local r=c and c:FindFirstChild(
        "HumanoidRootPart"
    )

    local hum=c and c:FindFirstChildOfClass(
        "Humanoid"
    )

    if #s<3 and r and hum
        and hum.Health>0
        and not p:GetAttribute("Trial") then

        for _,star in ipairs(sites:GetChildren()) do

            if not s:find(star.Name,1,true)
                and (star.Position-r.Position).Magnitude<7 then

                s..=star.Name
                d.stars=s

                if #s==3 then

                    p:SetAttribute(
                        "TrialEnd",
                        math.max(
                            now,
                            p:GetAttribute("TrialEnd") or 0
                        )+600
                    )

                end

                break
            end
        end
    end

    if p:GetAttribute("Hunt")~=s then
        p:SetAttribute("Hunt",s)
    end
end

task.spawn(function()

    while task.wait(.35) do

        local now=workspace:GetServerTimeNow()

        for p,d in pairs(profiles) do

            if d.ready then
                hunt(p,d,math.floor(now/86400),now)
            end

        end
    end
end)

]==]

-- SETTINGS EXPANSION

h=sub(h,"304,%s*226","304,326")
h=sub(h,"/%s*226","/326")

h..=[==[

local remote=game.ReplicatedStorage:WaitForChild("Wish")

local movie=button(
    panel,"Loading...",17,216,270,42
)

local function paintSkip()

    local off=P:GetAttribute("Film")==3

    movie.Text=off
        and "Skip animations    ON"
        or "Skip animations    OFF"

    movie.BackgroundColor3=
        off and mint or hex("343654")

    movie.TextColor3=
        off and dark or white

end

movie.Activated:Connect(function()

    if P:GetAttribute("Film") then

        remote:FireServer(
            "film",
            P:GetAttribute("Film")==3 and 1 or 3
        )

    end
end)

P:GetAttributeChangedSignal(
    "Film"
):Connect(paintSkip)

paintSkip()

-- INVITE FRIENDS

local invite=button(
    panel,"Invite friends",17,269,270,40
)

invite.Activated:Connect(function()

    local ss=game:GetService("SocialService")

    local ok=pcall(function()

        assert(ss:CanSendGameInviteAsync(P))

        ss:PromptGameInvite(P)

    end)

    if not ok then

        invite.Text="Invites unavailable"

        task.wait(2)

        invite.Text="Invite friends"

    end

end)

]==]

-- SYNCHRONIZE SETTINGS

u=between(u,
"scenes%.Activated",
"local%s+openPasses",
[[

local function updateFilm()

    mode=P.LocalPlayer:GetAttribute("Film") or 1

    scenes.Text="Scenes: "
        ..({"All","New","Off"})[mode]

end

P.LocalPlayer:GetAttributeChangedSignal(
    "Film"
):Connect(updateFilm)

updateFilm()

scenes.Activated:Connect(function()
    remote:FireServer("film",mode%3+1)
end)

]])

u=sub(u,'or%s+"STARFALL"','or "ROLE A AURA"')

-- LONGER CINEMATICS

u=sub(u,
"local%s+duration%s*=%s*8%s*%+%s*id%s*%*%s*0?%.05",
"local duration=13+id*.09")

-- DRAMATIC INTRO TEXT

u=sub(u,"local%s+beat%s*=%s*0",[[

local beat=0
local pulses=0

local omen=text(
    .5,.055,36,
    ({
        "TIME STANDS STILL",
        "THE SKY OPENS",
        "LAST LIGHT",
        "THE VEIL BREAKS",
        "STARS ALIGN"
    })[sky+1],
    ice
)

omen.Font=Enum.Font.Garamond

]])

-- CINEMATIC IMPACTS

u=sub(u,"local%s+last%s*=%s*count",[[

local function pulse(x,w)
    return math.max(
        0,1-math.abs(q-x)/w
    )^2
end

local kick=
    pulse(.267,.041)
    +pulse(.489,.044)
    +pulse(.638,.043)

if pulses<3 and
    q>=({.267,.489,.638})[pulses+1] then

    pulses+=1

    sound(
        "impact_explosion_03.mp3",
        .08+.035*pulses,
        .48+pulses*.06
    )

end

scale*=1+.115*kick

mid+=.008*kick*sin(36*t)

omen.TextTransparency=
    1-.88*ramp((q-.682)/.014)
    *(1-ramp((q-.714)/.014))

local last=count

]])

-- EXPANDING SHOCKWAVES

u=sub(u,
"for%s+j%s*=%s*count%s*%+%s*1%s*,%s*last%s+do",
[[

for _,at in ipairs({
    .267,.489,.638,.735
}) do

    local m=(q-at)/.077

    if m>0 and m<1 then

        local r=.14+ease(m)*1.65

        draw(5,0,0,r,r,t,ice,1-m)

        for j=1,low and 12 or 36 do

            local a=j*2.4+id
            local b=r*(.24+.28*(j*.618%1))

            draw(
                2,
                b*cos(a),
                b*sin(a),
                .155*(1-m),
                .004,
                a,
                tint,
                1-m
            )

        end
    end
end

-- ORBITAL CONSTELLATION

if q>.51 and q<.681 then

    local k=(q-.51)/.171

    local b=.37+.38*(1-ease(k))

    for j=1,12 do

        local a=j*pi/6+k*k*3.5

        draw(
            1,
            b*cos(a),
            b*sin(a),
            .18,.18,
            a,ice,sin(k*pi)
        )

        draw(
            2,
            b*cos(a),
            b*sin(a),
            .085,.009,
            a,ice,sin(k*pi)
        )

    end
end

-- BLACKOUT BEFORE REVEAL

if q>.66 and q<.735 then

    draw(
        2,0,0,4,4,0,
        black,
        ramp((q-.66)/.03)
    )

end

for j=count+1,last do

]])

-- CINEMATIC CAMERA

u=sub(u,"local%s+yaw%s*=",[[

local orbit=(q-.734)/.266

cam.FieldOfView=
    36+11*(1-burst)-4*ramp(orbit)

local yaw=.34*sin(orbit*math.pi*1.6)+

]])

-- ULTIMATE WINGS AND CROWN

u=sub(u,"if%s+rank%s*>%s*24%s+then",[[

if rank>=90 then

    for side=-1,1,2 do

        for j=1,12 do

            local a=j/12

            local col=
                rank==100 and mint or c

            piece(
                V(.36,3.8-1.68*a,.25),
                j%4==0 and white or col,

                function(t)

                    return C(
                        side*(1.1+a*3.85),
                        .14+3.1*a+.5*sin(t*2+a*3),
                        1.7
                    )*A(
                        0,0,
                        -side*(
                            .97-.54*a
                            +.15*sin(t*2)
                        )
                    )

                end,

                Enum.PartType.Ball
            )

        end
    end

    for j=1,10 do

        piece(
            V(.29,j%2==0 and .94 or .52,.29),
            gold,

            function(t)

                return C(
                    0,
                    3.5+.14*sin(2*t),
                    0
                )
                *A(0,t+j*pi/5,0)
                *C(1,0,0)
                *A(0,0,-.28)

            end
        )

    end

end

if rank>24 then

]])

-- GRAPHICS OPTIMIZATION

u=between(u,
"local function cleanup%(p%)",
"P%.PlayerRemoving:Connect%(cleanup%)",
[[

local function cleanup(p)

    local e=live[p]

    if e then
        e.model:Destroy()
        live[p]=nil
    end

end

]])

u=sub(u,
"if%s+root%s+and%s+camera%s+and%s+%(",
[[

local quality=P.LocalPlayer:GetAttribute("GardenQuality")

if p~=P.LocalPlayer and root and (
    quality==1 or (
        quality==2
        and camera
        and (root.Position-camera.CFrame.Position).Magnitude>45
    )
) then
    root=nil
end

if root and camera and (

]])

-- MAP GENERATOR

local C,V,A=CFrame.new,Vector3.new,CFrame.Angles

local pi,sin,cos=math.pi,math.sin,math.cos

local hex,M=Color3.fromHex,Enum.Material

local root=Instance.new("Model")
root.Name="PolarGarden"

local sites=Instance.new("Folder",root)
sites.Name="Stars"

local function part(cf,x,y,z,col,mat)

    local b=Instance.new("Part")

    b.Name="Garden"
    b.Anchored=true
    b.CanCollide=false
    b.CanTouch=false
    b.CanQuery=false
    b.CastShadow=false

    b.Size=V(x,y,z)
    b.CFrame=cf
    b.Color=hex(col)
    b.Material=mat or M.Neon
    b.Parent=root

    return b

end

local function glow(p,c)

    local l=Instance.new("PointLight",p)

    l.Color=hex(c)
    l.Brightness=1.45
    l.Range=13

end

local function dust(b,c,s)

    local p=Instance.new("ParticleEmitter",b)

    p.Texture="rbxasset://textures/particles/"
        ..(s>2 and "smoke_main.dds"
        or "sparkles_main.dds")

    p.Color=ColorSequence.new(hex(c))
    p.Size=NumberSequence.new(s,s*1.7)
    p.Transparency=NumberSequence.new(.32,1)
    p.LightEmission=.76
    p.Rate=4
    p.Speed=NumberRange.new(.4,2.4)
    p.SpreadAngle=Vector2.new(48,48)
    p.Lifetime=NumberRange.new(2,4)

end

local gold="FFD88B"
local mint="76FFE0"

local colors={
    "FFA166",
    "96DAFF",
    "FF92DA",
    "FFE874",
    "BFA0FF",
    "FF677A",
    "FFF4BF",
    "8D98FF",
    "70FDFF"
}

-- OUTER ISLAND UPGRADES

for _,m in ipairs(garden:GetChildren()) do

    local b

    for _,v in ipairs(m:GetChildren()) do

        if v.Name=="Terrace" and v.Size.Y==23 then
            b=v
            break
        end

    end

    if not b then continue end

    local p=b.CFrame.Position+V(0,1,0)

    local i=math.round(
        math.atan2(p.Z,p.X)*9/(2*pi)
    )%9+1

    local rot=A(0,-(i-1)*2*pi/9,0)

    local f=C(p)*rot
    local col=colors[i]

    -- COLLECTIBLE STARS

    if i~=1 then

        local star=part(
            f*C(-4,3.3,0)*A(0,0,.785),
            1.55,1.55,1.55,gold
        )

        star.Name=tostring(i)
        star.Parent=sites

        glow(star,gold)
        dust(star,gold,.46)

    end

    -- BRIDGE ENTRANCE LANTERNS

    for side=-1,1,2 do

        local pillar=rot*C(48,0,side*4.9)

        part(
            pillar*C(0,3,0),
            .66,6,.66,
            "303055",M.Marble
        )

        part(
            pillar*C(0,6,0),
            1.15,.34,1.15,
            gold,M.Metal
        )

        local lamp=part(
            pillar*C(0,6.86,0),
            .87,1.44,.87,
            gold
        )

        part(
            pillar*C(0,7.72,0),
            1.26,.23,1.26,
            "896141",M.Metal
        )

        if side==1 then
            glow(lamp,gold)
        end

        -- ROCKY CLIFFS

        for j=1,5 do

            local t=f*C(
                2*j-6,-4,side*8.8
            )

            part(
                t*A(.18*side,0,.15),
                2.7,
                8+4*sin(j+i),
                3.3,
                "30345C",
                M.Slate
            )

            part(
                t*C(0,3,0),
                2.8,1.55,3.5,
                "276465",
                M.Grass
            )

        end
    end

    -- WATERFALLS AND MIST

    for j=-2,2 do

        local len=32+9*cos(i+j)

        local x=10.9+sin(j)*.34

        local w=part(
            f*C(x,-len/2-1,j*.86),
            1.13,len,.87,
            j%2==0 and "66C9FF" or "AFDDFC",
            M.Glass
        )

        w.Transparency=.46

        if j==0 then

            local mist=part(
                f*C(x,-len,0),
                5,.3,5,col
            )

            mist.Transparency=1

            dust(mist,"BBDFFF",7)

        end

    end

    -- BLOSSOM TREES

    local tree=rot*A(0,-pi/9,0)*C(43,0,0)

    for j=1,7 do

        local y=7+sin(j*5)*1.5

        local at=tree
            *A(0,j*2*pi/7,0)
            *C(5,y,0)

        local flower=part(
            at,4,2.3,3.8,
            i%2==1 and "FA91C5" or "B3A3FF",
            M.Grass
        )

        flower.Shape=Enum.PartType.Ball

        part(
            at*C(0,-1.85,0),
            .06,2.6,.06,
            gold,M.Metal
        )

        part(
            at*C(0,-3.2,0),
            .3,.62,.3,
            gold
        )

        if j==1 then
            dust(flower,col,.27)
        end

    end

end

assert(#sites:GetChildren()==8,
    "Expected 8 outer shrines")

-- MAIN ISLAND LANDSCAPING

for j=1,9 do

    local f=A(0,-(j-.5)*2*pi/9,0)

    for k=-3,3 do

        local t=f*A(0,k*.067,0)*C(51,-4,0)

        part(
            t*A(0,0,-.21),
            4,
            8+4*cos(k),
            4,
            "2A3657",
            M.Slate
        )

        part(
            t*C(0,3,0),
            4.2,1.85,4.1,
            "347B76",
            M.Grass
        )

        if k%2==0 then

            part(
                t*C(2.3,-3,0),
                .09,7,.09,
                gold,M.Metal
            )

            part(
                t*C(2.3,-6.5,0)*A(0,0,.785),
                1,1,1,
                colors[j]
            )

        end

    end

end

-- OBBY CHECKPOINT DECORATIONS

for _,m in ipairs(workspace.SkyTrials:GetChildren()) do

    for _,b in ipairs(m:GetChildren()) do

        local k=b:GetAttribute("Index")

        if k and k%6==0 then

            for s=-1,1,2 do

                local t=b.CFrame*C(s*7.5,0,0)

                for j=1,3 do

                    part(
                        t*C(s*j*.86,j*.43,0)
                            *A(0,0,-s*.34),
                        .67,
                        2+j*1.42,
                        .67,
                        colors[m:GetAttribute("Difficulty")+1],
                        M.Glass
                    ).Transparency=.22

                end

                dust(
                    part(t,.8,.8,.8,gold),
                    gold,.32
                )

            end

        end

    end
end

-- CENTRAL STAR

local heart=part(
    C(0,13,-14.1),
    .6,.6,.6,mint
)

glow(heart,mint)
dust(heart,mint,.52)

for j=1,4 do

    part(
        C(0,13,-14.2)*A(0,0,j*pi/4),
        .13,
        j%2==0 and 7 or 4,
        .12,
        gold
    )

end

-- NORTHERN LIGHTS ENGINE

local sky=[==[

local P=game.Players.LocalPlayer

local V,C,A=Vector3.new,CFrame.new,CFrame.Angles

local sin,cos,pi=math.sin,math.cos,math.pi

local hex=Color3.fromHex

local dome=Instance.new("Model",workspace)
dome.Name="Borealis"

local function base(f,size)

    local b=Instance.new("Part")

    b.Anchored=true
    b.CanCollide=false
    b.CanQuery=false
    b.CanTouch=false
    b.Transparency=1
    b.Size=size
    b.CFrame=f
    b.Parent=dome

    return b

end

local anchor=base(C(),V(1,1,1))

dome.PrimaryPart=anchor

local curtains={}

local K=NumberSequenceKeypoint.new

local fade=NumberSequence.new({
    K(0,1),
    K(.48,.87),
    K(.82,.46),
    K(.91,.22),
    K(1,1)
})

-- 392 ANIMATED LIGHT STRIPS

for i=0,13 do

    local wall=base(
        A(0,i*2*pi/14,0)*C(0,165,375),
        V(750*math.tan(pi/14),330,.1)
    )

    local panel=Instance.new("SurfaceGui",wall)

    panel.Face=Enum.NormalId.Front
    panel.SizingMode=Enum.SurfaceGuiSizingMode.FixedSize
    panel.CanvasSize=Vector2.new(336,640)
    panel.LightInfluence=0

    for j=0,27 do

        local b=Instance.new("Frame",panel)

        b.AnchorPoint=Vector2.new(0,1)
        b.BorderSizePixel=0

        local grad=Instance.new("UIGradient",b)

        grad.Rotation=90
        grad.Transparency=fade

        grad.Color=ColorSequence.new(
            hex("AD58FF"),
            hex("55FFE1")
        )

        table.insert(curtains,{
            b,j,(28*i+14-j)*2*pi/392
        })

    end

end

-- SOFT CLOUD LAYERS

local clouds={}

for j=1,56 do

    local t=j*2.4

    local r=230+130*cos(j*5)^2

    local h=j%3==0 and 6
        or -56-62*sin(t)^2

    local b=base(
        C(r*cos(t),h,r*sin(t)),
        V(1,1,1)
    )

    local gui=Instance.new("BillboardGui",b)

    gui.LightInfluence=0

    gui.Size=UDim2.fromScale(
        238,109+42*cos(t)
    )

    for k=0,1 do

        local a=Instance.new("ImageLabel",gui)

        a.BackgroundTransparency=1

        a.Image=
            "rbxasset://textures/particles/smoke_main.dds"

        a.Size=UDim2.fromScale(1,1)

        a.Position=UDim2.fromScale(0,.12*k)

        a.ImageColor3=hex(
            k==0 and "CEAFFF" or "635BAC"
        )

        a.ImageTransparency=
            k==0 and .34 or .1

    end

    clouds[j]=gui

end

-- DAILY QUEST INTERFACE

local stars=workspace:WaitForChild(
    "PolarGarden"
):WaitForChild("Stars")

local ui=Instance.new(
    "ScreenGui",
    P:WaitForChild("PlayerGui")
)

ui.ResetOnSpawn=false
ui.Name="StarHunt"

local function label(parent,str)

    local b=Instance.new("TextLabel",parent)

    b.Text=str
    b.Size=UDim2.fromScale(1,1)
    b.Font=Enum.Font.GothamBold
    b.TextSize=13
    b.TextColor3=hex("FFE2AC")
    b.BackgroundColor3=hex("191937")
    b.BackgroundTransparency=.16

    Instance.new("UICorner",b)

    return b

end

local function mark(b)

    local board=Instance.new("BillboardGui",b)

    board.Name="StarMark"
    board.StudsOffset=V(0,2.1,0)
    board.MaxDistance=115
    board.Size=UDim2.fromOffset(95,26)

    label(board,"Daily star")

end

stars.ChildAdded:Connect(mark)

for _,b in ipairs(stars:GetChildren()) do
    mark(b)
end

local hunt=label(ui,"")

hunt.AnchorPoint=Vector2.new(.5,0)
hunt.Position=UDim2.new(.5,0,0,58)
hunt.Size=UDim2.fromOffset(285,34)

local untilTime=0

local function update()

    local s=P:GetAttribute("Hunt") or ""

    hunt.Text=#s>=3
        and "3/3   •   10 min of 2× luck added!"
        or "Stars "..#s.."/3   •   Visit islands for 10 min of 2× luck"

    untilTime=os.clock()+6

end

P:GetAttributeChangedSignal("Hunt"):Connect(update)

update()

-- CONTINUOUS SKY ANIMATION

while task.wait(.12) do

    local cam=workspace.CurrentCamera

    if not cam then continue end

    local t=os.clock()

    local low=P:GetAttribute("GardenQuality")==1

    dome:PivotTo(C(cam.CFrame.Position))

    for _,v in ipairs(curtains) do

        local b,j,a=table.unpack(v)

        local w=sin(a*5+t*.22)
            +.46*sin(13*a-t*.41)

        local x=.5+.5*sin(a*3+t*.16)

        b.Position=UDim2.fromScale(
            j/28,
            .82+.093*w
        )

        b.Size=UDim2.fromScale(
            1/28,
            .48+.16*x+.06*sin(a*61+t)
        )

        b.BackgroundColor3=hex("75FFDA"):Lerp(
            hex("F78BFF"),
            x
        )

        b.BackgroundTransparency=
            .17+.1*cos(7*a+t*.2)

    end

    for j,b in ipairs(clouds) do
        b.Enabled=not low or j%2==0
    end

    local s=P:GetAttribute("Hunt") or ""

    hunt.Visible=t<untilTime
        and not P:GetAttribute("Trial")

    for _,b in ipairs(stars:GetChildren()) do

        local done=#s>=3
            or s:find(b.Name,1,true)~=nil

        if b:FindFirstChild("StarMark") then
            b.StarMark.Enabled=not done
        end

        b.LocalTransparencyModifier=
            done and 1 or 0

        b.CFrame=C(b.Position)*A(.785,t,.785)

        for _,v in ipairs(b:GetChildren()) do

            if v:IsA("PointLight")
                or v:IsA("ParticleEmitter") then

                v.Enabled=not done

            end

        end

    end

end

]==]

-- BACKUP PREVIOUS SCRIPTS

local backup=Instance.new("Folder")

backup.Name="BeforePolar"
backup.Parent=game.ServerStorage

for _,b in ipairs({G,U,H}) do
    b:Clone().Parent=backup
end

local old=workspace:FindFirstChild("StarfallSky")

if old then
    old.Parent=backup
end

local floor=workspace:FindFirstChild("Baseplate")

if floor and floor:IsA("BasePart")
    and floor.Size.X>400
    and floor.Size.Z>400 then

    floor.Parent=backup

end

-- NIGHT LIGHTING

L.ClockTime=21.6
L.Brightness=2.5

L.Ambient=hex("7774A0")
L.OutdoorAmbient=hex("838CCD")

local air=L:FindFirstChildOfClass("Atmosphere")
    or Instance.new("Atmosphere",L)

air.Color=hex("AAAEFA")
air.Decay=hex("7667C1")
air.Density=.21
air.Haze=.86
air.Glare=0

local stars=L:FindFirstChildOfClass("Sky")
    or Instance.new("Sky",L)

stars.StarCount=3000
stars.MoonAngularSize=13

local bloom=L:FindFirstChildOfClass("BloomEffect")
    or Instance.new("BloomEffect",L)

bloom.Intensity=.28
bloom.Size=29
bloom.Threshold=1.26

-- ROBLOX ATMOSPHERIC CLOUDS

local terrain=workspace:FindFirstChildOfClass("Terrain")

if terrain then

    local cloud=terrain:FindFirstChildOfClass("Clouds")
        or Instance.new("Clouds",terrain)

    cloud.Cover=.19
    cloud.Density=.44
    cloud.Color=hex("A49CDF")

end

-- INSTALL EVERYTHING

root.Parent=workspace

local client=Instance.new("LocalScript")

client.Name="Borealis"
client.Source=sky
client.Parent=F

U.Source=u
H.Source=h
G.Source=g

print("======================================")
print("ROLE A AURA INSTALLED")
print("Northern lights enabled")
print("Cloud system upgraded")
print("Cinematics extended")
print("Daily star hunt enabled")
print("Skip animations enabled")
print("Map decorations installed")
print("Previous scripts backed up")
print("Press F5 to play")
print("======================================")
