-- RealUniform. Draw-time selections never write a live soldier's game fields.
local F={}
local ms,rig,kits,poses=modularSoldiers,soldierRig,soldierKits,soldierPoses
local g=love.graphics
local function opt() return QM and QM.settings and QM.settings.realuniform or {} end
-- Family, title, jacket, trousers, shell, cut, fabric, cover, detail.
local specs={
 {"heer","Wehrmacht","434b46","4b4d40","434b4c"},
 {"heer","Gaiters","414943","494c3f","444c4b","wrap"},
 {"heer","Camouflage","666348","515348","68644d","wrap","splitter","splitter"},
 {"heer","Winter","353f3e","444735","3d4647","coat",nil,nil,"gloves"},
 {"heer","Autumn","484f45","444438","444949","coat"},
 {"heer","Winter camouflage","e2e4df","494b3e","eceee7","short",nil,nil,"whiteband"},
 {"heer","Zeltbahn","696142","474b40","6a6348","tent","shelter","shelter"},
 {"ss","Autumn side","68462f","413e37","764f32","wrap","fall","fall"},
 {"ss","Summer side","43533a","383c36","465a39","wrap","summer","summer"},
 {"ss","No camouflage","404a43","333833","353e3e"},
 {"ss","Erbsenmuster","5c4233","523c31","373a38","full","pea",nil,"cap"},
 {"ss","Charkow parka","62614a","4e5143","73573f","parka",nil,"fall","fur"},
 {"ss","Tuchmantel","373f3c","474838","353e40","coat",nil,nil,"gloves"},
 {"ss","Smock and cover","6b4833","434539","714c36","two","fall","fall","gloves"},
 {"us","M41 jacket / M43 trousers","a5a086","414738","444635","wrap"},
 {"us","29th Infantry / M43","545844","414836","424735","wrap",nil,nil,"division"},
 {"us","Frogskin and scrim","83805b","747650","5e613e","full","frog",nil,"scrim"},
 {"para","M42 jumpsuit","878469","817f62","545a42","jump",nil,nil,"airborne"},
 {"us","Melton overcoat","69503b","544832","d9d9cf","coat",nil,nil,"gloves"},
 {"us","Improvised winter whites","e3e2dc","484939","f0efe6","short",nil,nil,"scarf"},
 {"us","Ski uniform","e1e1d9","dfdfd8","e4e6db","wrap",nil,nil,"ski"},
 {"ss","Autumn oak / Erbsen","755035","514335","3f433b","full","fall",nil,"peaLegs"},
 {"ss","Oak helmet cover","75462d","483f32","784b2e","full","fall","fall","peaLegs"},
 {"ss","Summer foliage","46543b","414536","46563c","wrap","summer","summer","leaves"},
 {"luft","Luftwaffe field jacket","545946","454c51","414a4d","tent","splitter",nil,"blue"},
 {"volks","M43 field cap","495047","4d5346","454b40","wrap",nil,nil,"cap"},
 {"heer","Tuchmantel and hood","474d49","444a42","444c4b","coat",nil,nil,"hood"},
 {"heer","White cloth and smock","f0f0e8","414641","ecece7","short",nil,nil,"hood"},
 {"heer","Splitter smock","757052","4a5044","716e58","short","splitter","splitter","hood"},
 {"luft","Luftwaffe winter","455056","43494d","42494b","coat",nil,nil,"hood"},
 {"volks","Volkssturm winter","42463f","474a43","474d44","coat",nil,nil,"hood"},
 {"ss","Tuchmantel and hood","3d4440","454940","3b413e","coat",nil,nil,"hood"},
 {"ss","Oak smock over coat","6f482e","464b42","424845","two","fall","fall","hood"},
 {"ss","Charkow / white cover","d5d8d1","949698","e5e7de","parka",nil,nil,"fur"},
 {"ss","Charkow / Splitter trousers","d2d3ce","7a795f","e6e7db","parka","splitter",nil,"legs"},
 {"heer","Zeltbahn / Splitter cover","686147","474939","797458","tent","shelter","splitter","leaves"}
}
F.specs=specs
local groups={
    {id="heer",title="Heer",base=1,field={1,2,3,5,7,29,36}},
    {id="ss",title="Waffen-SS",base=8,field={8,9,10,11,22,23,24}},
    {id="luft",title="Luftwaffe",base=25,field={25}},
    {id="volks",title="Volkssturm",base=26,field={26}},
    {id="us",title="US Infantry",base=15,field={15,16,17}},
    {id="para",title="US Airborne",base=18,field={18}}
}
local byGroup={}
for _,family in ipairs(groups) do
    byGroup[family.id]=family;family.all={}
    for i,s in ipairs(specs) do if s[1]==family.id then table.insert(family.all,i) end end
end
F.groups=groups
local patterns={
    splitter={"333c2d","875e40","b5aa85",.056,2.75},
    shelter={"383c24","815232","a8986a",.073,2.95},
    fall={"30251b","9b562c","b88049",.072,2.4},
    summer={"1c2e23","6e773a","99965b",.076,2.5},
    pea={"30261f","906447","bc995e",.144,1.48},
    frog={"485133","725238","b4a578",.058,2.9}
}
local function shade(s,n)
    return (s:gsub("..",function(v)
        return string.format("%02x",math.min(255,math.max(0,tonumber(v,16)+n)))
    end))
end
local function ink(v) g.setColor(rig.hex(v)) end
local function line(v,w,...)
    ink(v); g.setLineWidth(w); g.line(...)
end
local function box(v,x,y,w,h,r)
    ink(v);g.rectangle("fill",x,y,w,h,r or 0)
end
local function mesh(edge,fill,pts,width)
    ink(fill)
    for _,tri in ipairs(love.math.triangulate(pts)) do g.polygon("fill",tri) end
    if edge then ink(edge);g.setLineWidth(width or 1);g.polygon("line",pts) end
end
local function disk(col,x,y,r) ink(col);g.circle("fill",x,y,r) end
local black="111410"
local function insignia(x,y,r)
    disk(black,x,y,r+.52)
    disk("a3a6a3",x,y,r)
    ink("294966");g.arc("fill","pie",x,y,r,-math.pi*.5,math.pi*.5)
    disk("a3a6a3",x,y-r*.5,r*.5)
    disk("294966",x,y+r*.5,r*.5)
end
local function flag()
    box("312c23",-4.35,-3.2,8.7,6.4)
    box("ddd6b9",-3.8,-2.6,7.6,5.2)
    for i=0,2 do box("b25440",-3.8,-2.5+i*2,7.6,.88) end
    box("384d6a",-3.8,-2.5,3.5,2.9)
end
local function scrim(x,y,foliage)
    local tones=foliage and {"626c38","78814b","495b2b","41482a"} or {"847451","575534","968b66","3b4828"}
    for i=1,17 do
        local a=i*2.4
        local r=3.3+(i%5)*1.47
        g.push();g.translate(x+math.cos(a)*r,y+math.sin(a)*r*.91);g.rotate(a+.73)
        box("2b2c1c",-2.7,-1.5,5.8,3.2,.6);box(tones[i%4+1],-2.3,-1,5,2,.5)
        g.pop()
    end
end
local function printCover(name,x,y,sx,sy)
    local p=patterns[name];if not p then return end
    g.push();g.translate(x,y);g.scale(sx,sy)
    for i=1,22 do
        local a,r=i*2.4,math.sqrt(i/22)*7.55
        local xx,yy=math.cos(a)*r,math.sin(a)*r
        ink(p[1+i%3])
        if name=="splitter" then
            g.polygon("fill",xx-2,yy-1.3,xx+1,yy-1.8,xx+2.1,yy+.9,xx-.8,yy+2.1)
        else g.ellipse("fill",xx,yy,1.25+i%4*.27,1.05+i%3*.31) end
    end
    g.pop()
end

-- Hand-plotted at the rig's 100px scale. The soldier faces +Y. Separate
-- outlines keep the wide rear skirt and short front peak visible at 50%.
local skirt={-10.2,5,-11.9,2.4,-12.1,-4.4,-10.9,-8.9,-8.2,-11.6,-4.5,-12.8,4.5,-12.8,8.2,-11.6,10.9,-8.9,12.1,-4.4,11.9,2.4,10.2,5,8.3,5.5,7.3,9.2,4.4,11.2,0,11.8,-4.4,11.2,-7.3,9.2,-8.3,5.5}
local shell={-9.5,1.2,-9.3,-4,-7.7,-7.8,-4.4,-9.9,0,-10.6,4.4,-9.9,7.7,-7.8,9.3,-4,9.5,1.2,8.3,5.4,5.3,8.2,0,9.5,-5.3,8.2,-8.3,5.4}
local m1={-10,2,-9.7,-4.6,-7.6,-8.1,-4.1,-10.2,0,-10.9,4.1,-10.2,7.6,-8.1,9.7,-4.6,10,2,8.8,7.1,5.1,10,0,10.7,-5.1,10,-8.8,7.1}
local function helmet(k)
    local c,t=k.colors,k.detail
    g.setLineJoin("bevel")
    if t=="cap" then
        mesh(black,"242622",{-8,1,8,1,7.5,10,4,12,-4,12,-7.5,10},1.6)
        mesh(black,c.helmet,{-9,-6,-6,-10,6,-10,9,-6,8,5,0,7,-8,5},1.9)
        line(shade(c.helmet,24),1.1,-6,-6,0,-8,6,-6)
        line(black,1,-7,2,0,4,7,2);disk("a9a994",0,5,1)
        return
    end
    if k.us then
        mesh(black,c.helmetDark,m1,2.1)
        ink(c.helmet);g.ellipse("fill",-.3,-.8,8.65,8.85)
        line(shade(c.helmet,31),1,-6,-4,-3,-7,1,-8,4,-7)
        line(shade(c.helmet,-7),1.25,-7.6,6.5,0,8.8,7.6,6.5)
        if t=="division" then insignia(-5,3,3.15) end
        if t=="ski" then line("525944",2,-9.1,-.5,0,1,9,-.5) end
        if t=="scrim" or t=="airborne" then scrim(0,0) end
        return
    end
    mesh(black,c.helmetDark,skirt,2)
    line(shade(c.helmet,17),1.05,-10.5,1,-10.5,-5,-9.5,-8,-6.2,-10.8,-3,-11.6,3.5,-11.6,7,-10.4)
    mesh(shade(c.helmet,-40),c.helmet,shell,1.15)
    printCover(k.cover,0,-.7,.94,1)
    line(shade(c.helmet,33),1.05,-7.3,-3.5,-6,-6,-3,-8,1,-8.5,3,-8)
    line(shade(c.helmet,-14),1.3,6,-6.6,8,-3.5,8,1.5,6,5.4)
    line(shade(c.helmet,10),1.05,-6,8.3,0,10.25,6,8.3)
    for _,x in ipairs({-8,8}) do disk("22241f",x,.4,1.05);disk(shade(c.helmet,52),x-.2,.18,.49) end
    if t=="whiteband" then line("545a52",1.7,-10,-1,-5,0,5,0,10,-1) end
    if t=="leaves" then line("424633",1.8,-10,1,0,2,10,1);scrim(0,0,true) end
end

local function fabric(key,i)
    local p=patterns[key]
    if not p then return end
    return {seed=79*i,density=p[4],margin=1,spots={{p[1],5,.94,p[5]},{p[2],3,1,p[5]*1.14},{p[3],2,.6,p[5]*.78}}}
end
local function make(i,s)
    local us=s[1]=="us" or s[1]=="para"
    local cut,detail=s[6],s[9]
    local base=cut=="jump" and "para" or (us and "allied" or "axis")
    local k=kits.copy(kits[base])
    local c=k.colors
    k.name,k._handImages="ru_"..i,nil
    poses.addKit(k.name,base,true)
    k.realIndex,k.us,k.cut,k.detail,k.cover,k.pose=i,us,cut,detail,s[8],base
    c.uniform,c.uniformMid,c.uniformLight,c.uniformShade=s[3],shade(s[3],6),shade(s[3],24),shade(s[3],-21)
    c.trousers,c.helmet,c.helmetDark=s[4],s[5],shade(s[5],-26)
    c.helmetOutline,c.outline,c.armOutline,c.torsoOutline="171916","10120f","111310","161915"
    c.gaiter,c.boot,c.bootLight,c.sole="65634f","1e1e1c","403c34","373632"
    if us then
        c.strap,c.strapY,c.strapLight,c.belt,c.pouch="756b4e","766842","a39b72","484935","696b46"
        c.gear,c.gearShade,c.gaiter,c.boot,c.bootLight="7e7452","594e37","78765f","372d23","524331"
        if cut=="jump" then c.gaiter="4e3e2d" end
    else
        c.strapY,c.strapLight,c.belt,c.pouch="302c24","73674c","211e1a","312d27"
        c.bag,c.bagLight,c.roll,c.rollShade="5c5742","797257","565842","313326"
    end
    c.sleeve,c.sleeveLight,c.sleeveShade,c.smockHem=c.uniform,c.uniformLight,c.uniformShade,c.uniformShade
    if detail=="blue" then c.sleeve,c.sleeveLight,c.smockHem="404b52","5a676b","30383c" end
    k.shading={light=c.uniformLight,steps=4,rimDark=.31,coreLight=.69}
    k.legShading={light=shade(c.trousers,19),steps=4,rimDark=.28,coreLight=.45}
    k.arm.cuffSeam=true
    k.leg.angularTrousers="straight"
    k.leg.camo=cut=="full" or detail=="legs"
    local gaiter=cut=="wrap" or cut=="full" or (us and cut~="jump")
    if gaiter then
        k.leg.gaiter,k.leg.heelOnShin=.59,nil
        k.leg.gaiterShading={light=shade(c.gaiter,17),steps=4,rimDark=.29,coreLight=.67}
    elseif not us then c.gaiter="272822" end
    if detail=="ski" then c.gaiter="c9cbc0" end
    k.parts.helmet={rx=10,ry=11,draw=helmet}
    k.camo=fabric(s[7],i)
    if detail=="legs" then k.camo.trousersOnly=true end
    if detail=="gloves" or detail=="hood" or detail=="scarf" or detail=="ski" or detail=="legs" or detail=="fur" then
        k.gloves=true;c.skin,c.skinShade="4c4943","282624"
    end
    local d={steelHelmet=not us and detail~="cap",fieldCap=detail=="cap" and c.helmet or nil,
        dy=5,edge="161614",belt=us and (cut=="jump" and "para" or "pouches") or "waist",
        straps=us and "827953" or "2c2821",boots=gaiter and "gaiters" or "tall",boot=c.boot,
        camoScale=1.17,camoCoat=not k.leg.camo,beltColor=c.belt,hair="3e3325",hairShine="5b4933"}
    d.coat=cut=="coat" or cut=="tent" or cut=="parka" or cut=="two"
    d.smock=cut=="tent"
    if cut=="parka" then d.shirt="a89f89" end
    if cut=="two" then
        d.belt="vg";d.shirt="4c4c42";d.camoCoat=false
        c.sleeveShade,c.sleeveLight="39413c","646959"
    end
    if s[1]=="volks" then
        c.armband,c.armbandShade="a23027","52251f"
        k.arm.bandSide,d.bandSide="right","right"
    end
    if s[5]:sub(1,1)=="e" then
        c.roll,c.rollShade,c.bag,c.bagLight="d5d6ca","959991","c2c4bb","e8e9e2"
        if detail=="scarf" then c.gear,c.gearShade="d0cec3","aea99e" end
    end
    if cut=="coat" or cut=="parka" or cut=="short" or cut=="two" then
        k.parts.ruCollar={draw=function()
            line(c.uniformShade,5,-16,-3,-11,-12,0,-16,10,-13,16,-4)
            line(detail=="fur" and "aa9976" or c.uniformLight,2.5,-16,-3,-11,-12,0,-16,10,-13,16,-4)
        end}
        k.body[#k.body+1]={"ruCollar",0,0,0}
        if k.proneBody then k.proneBody[#k.proneBody+1]={"ruCollar",0,0,0} end
    end
    if detail=="division" or detail=="airborne" then
        k.parts.ruPatch={draw=detail=="airborne" and flag or function() insignia(0,0,3.7) end}
    end
    k.dead=d
    return k
end

-- Side-on details in the 94 x 116 body coordinate system.
local function sideArt(k)
    local c,detail=k.colors,k.detail
    g.setLineJoin("bevel")
    if k.cut=="short" then
        mesh(black,c.uniform,{31,64,61,64,68,76,52,78,42,76,25,76},1.3)
        line(c.uniformShade,1,35,66,33,73,55,74,59,70)
        if k.cover=="splitter" then
            for i=1,17 do box(patterns.splitter[1+i%3],31+i*11%32,66+i*3%8,3,2) end
        end
    end
    if k.cut=="tent" then
        line("28281d",1.4,30,35,43,47,60,33)
        for i=0,3 do disk("a39d7e",45.8,36+i*5,.85) end
    end
    if not k.us then
        box("201e19",29,55,35,8,1)
        for _,x in ipairs({29,35,40,51,56,61}) do
            box(black,x-1,55.5,6,9,1)
            box("3e3932",x,56,4.2,3.1,.45)
            line("66645e",.8,x+.6,57,x+3.3,57)
            disk("756647",x+2,60.9,.63)
        end
        box("82827a",45,57,5.5,5);box("3c3c36",46.2,58,3,3)
        for i=1,3 do disk("787c70",46,35+5*i,.9) end
    end
    if detail=="peaLegs" then
        for j=1,60 do
            local y=68+j*13%24
            local x=(j%2==1 and 33 or 48+(y-68)*.48)+j*5%10
            box(patterns.pea[1+j%3],x,y,2.5,2,.4)
        end
    end
    if k.gloves then
        mesh("211d19","e9b889",{35,7,49,7,50,11,52,13,51,16,47,17,47,20,52,21,50,25,45,26,44,29,40,27,35,19},1.2)
    end
    if detail=="scarf" or detail=="hood" or detail=="ski" or detail=="fur" or detail=="legs" then
        local col=detail=="fur" and "a09880" or (k.us and "666456" or c.uniformShade)
        mesh("242521",col,{33,11,39,12,40,19,51,18,53,24,48,30,37,27,31,23},1)
        line(shade(col,29),1.3,34,18,40,23,49,22)
        line(shade(col,-23),1.1,38,24,45,26,51,23)
    end
    if k.us then
        mesh(black,c.helmet,{30,12,31,5,35,0,41,-2,48,-1,52,2,54,7,57,9,57,10,46,11,33,16,30,16},1.65)
        line(c.helmetDark,2,31,14,44,9.8,55,9)
        line(shade(c.helmet,29),1.1,33,6,37,2,44,1)
        if detail=="scrim" or detail=="airborne" then
            g.push();g.translate(41.5,6.5);g.rotate(-.27);g.scale(1.04,.68);scrim(0,0);g.pop()
        elseif detail=="ski" then line("45483c",2,31,9,45,6,53,6)
        elseif detail=="division" then insignia(42,5,3.5);insignia(65,34,3.5) end
        if detail=="airborne" then g.push();g.translate(25.7,36);g.rotate(-.6);flag();g.pop() end
    elseif detail~="cap" then
        if k.cover then printCover(k.cover,42.5,5.8,1.14,.72) end
        if detail=="leaves" then
            g.push();g.translate(41,5.7);g.scale(1.13,.69);scrim(0,0,true);g.pop()
        end
        line(detail=="whiteband" and "4a4e4a" or shade(c.helmet,-18),1.45,31,11,39,10,47,7.8,54,7.8)
        disk(shade(c.helmet,-34),37,6.6,1)
        line("554632",.97,37,13,41,22,49,25)
    end
    if detail=="cap" then
        mesh(black,c.helmet,{30,9,30,3,34,.5,45,-2,49,-2.5,50,3,49,6,36,10},1.3)
        line(shade(c.helmet,22),1,31,4,44,1.5,48,2)
        mesh(black,c.helmetDark,{31,8,43,5,51,4,59,6,59,7.5,48,8,32,12},1.4)
        disk("b6b398",46,3.5,1.2)
    end
    line("45362b",.96,46,13.8,48.3,13.6)
end
local prevDead=soldierDead.draw
function soldierDead.draw(k,p)
    prevDead(k,p)
    if not k.realIndex then return end
    g.push("all")
    g.translate(-47,-p.size[2]/2+k.dead.dy)
    sideArt(k)
    g.pop()
end
local function patchedPose(k,source)
    local p=source.flipY or source
    local a=k.detail=="airborne" and "left" or "right"
    local arm=p[a]
    if not (p.helmet and arm and arm.elbow) then return source end
    local sx,sy=unpack(k.shoulders[a])
    local r=math.rad(p.body and p.body.angle or 0)
    local x=arm.shoulder and arm.shoulder[1] or p.helmet[1]+sx*math.cos(r)-sy*math.sin(r)
    local y=arm.shoulder and arm.shoulder[2] or p.helmet[2]+sx*math.sin(r)+sy*math.cos(r)
    local dx,dy=arm.elbow[1]-x,arm.elbow[2]-y
    local copy=kits.copy(source)
    local face=copy.flipY or copy
    face.extra=face.extra or {}
    table.insert(face.extra,{"ruPatch",x+dx*.59,y+dy*.59,math.deg(math.atan2(dy,dx))%180-90})
    return copy
end
local made,frames={},{}
local aliases={analyze="observe",brief="idle",bazookaFired="bazooka2",faustFired="bazooka1"}
local function kit(i)
    made[i]=made[i] or make(i,specs[i])
    return made[i]
end
function F.head(i)
    local k=kit(i)
    if k.head then return k.head end
    local canvas=g.newCanvas(224,224)
    g.push("all");g.setCanvas(canvas);g.origin();g.setScissor();g.setShader()
    g.clear(0,0,0,0);g.translate(112,112);g.scale(7);helmet(k);g.pop()
    local data=canvas:newImageData();k.head=g.newImage(data)
    data:release();canvas:release()
    return k.head
end
function F.image(i,state)
    if not specs[i] or not state or state=="deadBBQ" or state:match("^buringMan") then return end
    local k=kit(i)
    local f=frames[i] or {};frames[i]=f
    if f[state]==nil then
        local pose=state=="dead" and {dead=true,size={94,124}} or poses.get(state,k.pose)
        if state=="jagerMove" then
            pose=kits.copy(poses.get(state,"jager"))
            pose.extra=nil
        end
        if not pose and aliases[state] then pose=poses.get(aliases[state],k.pose) end
        if not pose then pose=poses.get(state,k.us and "axis" or "allied") end
        if pose and k.parts.ruPatch and not pose.dead then pose=patchedPose(k,pose) end
        local ok,img=false,nil
        if pose then
            g.push("all");g.setShader();g.setScissor();g.setColor(1,1,1,1);g.setBlendMode("alpha")
            ok,img=pcall(rig.bake,k,pose)
            g.pop()
        end
        if not ok and img then print("[RealUniform] "..i.." / "..state.." "..tostring(img)) end
        f[state]=ok and img or false
    end
    return f[state] or nil
end

-- German Side keeps the player's faction "allied" and changes its draw
-- tag for the duration of drawState0. Resolve both sides of that handoff.
local families={axis="heer",ss="ss",volks="volks",luft="luft",allied="us",grunt="us",para="para"}
local gsTags={gsWehr="axis",gsSs="ss",gsOfficer="officer",gsCommando="frie",gsFj="fj",gsFeld="feld",
    gsVolks="volks",gsVg="vg",gsLuft="luft",gsJager="jager",gsYank="allied"}
local secondary={feld="heer",frie="heer",vg="heer",officer="heer",jager="heer",crew="heer",fj="luft",sarge="us"}
local rogue={ss="ss",brand="frie",wehr="axis"}
local function resolve(s)
    if s.modularVariant then return end
    local gs=rawget(_G,"germanSide")
    if gs and gs.active and gs.active() then
        if s.gsYank then return "allied" end
        if s.gsRogue then return rogue[s.gsRogue] end
        if gsTags[s.tag] then return gsTags[s.tag] end
        if s.faction=="allied" and s.tag=="allied" then
            if s.spec=="officer" then return "officer" end
            local group=gs.GROUP_DRAW and gs.GROUP_DRAW[s.gsGroup]
            if group then return group.from end
            if s.spec=="commando" then return "frie" end
            return "axis"
        end
        if s.faction=="axis" and (s.gsUsCommando or s.gsEliteKit or (gs.UNIFORMS and gs.UNIFORMS[s.tag])) then return end
        return gs.DRAW_AS and gs.DRAW_AS[s.tag]
    end
    if s.faction=="allied" and s.tag=="crew" then return end
    return s.tag
end
local overrides={}
local function selectFor(f,s,o)
    local n=overrides[f.id] or tonumber(o[f.id]) or f.base
    if n==-2 then return nil end -- Leave the original graphics in place.
    if n>0 and specs[n] then return n end
    local pool=n==-1 and f.all or f.field
    local id=tonumber(s.id)
    if not id then
        id=0;local str=tostring(s.id or s.name or "")
        for j=1,#str do id=(id*31+str:byte(j))%100003 end
    end
    return pool[1+math.floor(id)%#pool]
end
function F.pick(s)
    if type(s)~="table" then return end
    local tag=resolve(s)
    local o=opt()
    local fam=families[tag] or (o.specialists and secondary[tag])
    if fam then return selectFor(byGroup[fam],s,o) end
end
local oldFrame,oldDeco=ms.frame,ms.decoFrame
function ms.frame(s)
    local i=F.pick(s)
    if i then
        local img=F.image(i,s.state)
        if img then return img end
    end
    return oldFrame(s)
end
function ms.decoFrame(d)
    if d and d.fieldKit then
        local img=F.image(d.fieldKit,"dead")
        if img then return img end
    end
    return oldDeco(d)
end
-- Mud and Gore 0.4.0 looks up this legacy name before preparing fragments.
if not rawget(_G,"FieldUniforms") then _G.FieldUniforms=F end

-- Fitting room. The six persistent settings are read only. Trials are
-- temporary, per group and can be cleared without reloading a save.
local showing,index,view,angle=false,1,1,math.pi
local views={"idle","aim","proneAim","pinned","pinCover","reload3","fragThrow2","call","dead"}
local labels={"At ease","Aim","Prone","Pinned","In cover","Reload","Throw","Radio","Fallen"}
local fonts={}
local function text(str,x,y,size,color,w,align)
    if not fonts[size] then fonts[size]=g.newFont(size) end
    g.setFont(fonts[size]);ink(color or "eae8db")
    g.printf(str,x,y,w or 1000,align or "left")
end
local function sprite(img,x,y,r,z)
    if img then
        ink("ffffff");g.draw(img,x,y,r,z,z,img:getWidth()*.5,img:getHeight()*.5)
    end
end
-- This reference rifle is used only in the fitting room. MnB draws the
-- actual equipped weapon separately over the live body.
local function referenceRifle(i,state,x,y,r,z)
    if state~="idle" and state~="aim" and state~="proneAim" then return end
    local p=poses.get(state,kit(i).pose)
    local a,b=p.left.hand,p.right.hand
    if state=="proneAim" then a,b=b,a end
    g.push("all")
    g.translate(x,y);g.rotate(r);g.scale(z);g.translate(a[1],a[2])
    g.rotate(math.atan2(b[2]-a[2],b[1]-a[1]))
    box("141411",-15,-2,67,4,.75)
    box("646458",12,-1,39,1)
    box("171712",44,-3,2,6)
    mesh("141412","735536",{-15,-3,-6,-1.8,2,-2.8,37,-2,38,1.5,15,2.3,0,2,-13,4},1.3)
    line("ad8961",.8,1,-1.4,35,-1.2)
    box("242422",3,-2.2,10,4.4,.4);box("85847a",4,-1.4,8,1)
    box("252422",29,-2.5,2,5);box("252422",34,-2.3,2,4.5)
    g.pop()
end
local function panel()
    g.origin();g.setScissor();g.setShader();g.setStencilTest();g.setBlendMode("alpha")
    local w,h=g.getDimensions();local z=math.min(w/1100,h/670)
    g.setColor(.04,.047,.039,.75);g.rectangle("fill",0,0,w,h)
    g.translate(w*.5,h*.5);g.scale(z);g.translate(-525,-312)
    box("191f1c",0,0,1050,624,8)
    local s=specs[index]
    local f=byGroup[s[1]]
    local trial=overrides[f.id]
    text("RealUniform",29,19,27)
    text("FITTING ROOM     /     "..string.format("%02d    OF    %02d",index,#specs),0,28,15,"c1bfaa",1020,"right")
    box("465045",28,68,994,1)
    text(f.title:upper(),30,87,15,"deb76e")
    text(s[2],30,112,25)
    text(trial and ("Session trial    /    "..specs[trial][2]) or "Using profile settings",380,111,17,"b9c8aa",640,"right")
    for n,v in ipairs({{"OVERHEAD   /   "..labels[view]:upper(),28,390},{"HEADGEAR",426,230},{"FALLEN",664,358}}) do
        box("555d43",v[2],158,v[3],310,3)
        text(v[1],v[2]+14,171,14,"e0e5cd")
    end
    local selected=F.image(index,views[view])
    if selected then
        local scale=math.min(3.35,260/math.max(selected:getDimensions()))
        if view==3 then scale=1.38 elseif view==2 then scale=2.48 end
        referenceRifle(index,views[view],223,316,angle,scale)
        sprite(selected,223,316,view==9 and 0 or angle,scale)
    end
    sprite(F.head(index),541,302,angle,.87)
    sprite(F.image(index,"dead"),843,325,0,2.08)
    referenceRifle(index,"idle",511,429,math.pi,.5)
    sprite(F.image(index,"idle"),511,429,math.pi,.5)
    sprite(F.image(index,"dead"),572,426,0,.51)
    text("Left / Right    Uniform        Up / Down    Pose        R    Rotate        Tab    Next group",31,490,17)
    text("Enter    Try for "..f.title.."        Backspace    Clear all trials        Ctrl + F7    Close",31,525,17,"ddbd7e")
    box("465045",28,570,994,1)
    text("Trials last until restart. Save choices in Mod Settings. The battle keeps running.",31,585,15,"afb9ab")
end
function F.toggle() showing=not showing end
local draw,press=love.draw,love.keypressed
function love.draw(...)
    if draw then draw(...) end
    if showing then
        local depth=g.getStackDepth()
        g.push("all")
        local ok,err=pcall(panel)
        while g.getStackDepth()>depth do g.pop() end
        if not ok then showing=false;print("[RealUniform] "..tostring(err)) end
    end
end
function love.keypressed(key,...)
    if showing then
        if key=="right" then index=index%#specs+1
        elseif key=="left" then index=(index-2)%#specs+1
        elseif key=="up" then view=(view-2)%#views+1
        elseif key=="down" then view=view%#views+1
        elseif key=="r" then angle=angle+math.pi/4
        elseif key=="tab" then
            for j,f in ipairs(groups) do
                if f.id==specs[index][1] then index=groups[j%#groups+1].base;break end
            end
        elseif key=="return" or key=="kpenter" then overrides[specs[index][1]]=index
        elseif key=="backspace" then overrides={}
        elseif key=="escape" then showing=false
        elseif press then return press(key,...) end
        return
    end
    if press then return press(key,...) end
end
return F
