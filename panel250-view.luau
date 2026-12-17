-- Split-panel presentation only. The existing licensed controller owns all access.
return function(D)
    local gui,RunService=D.gui,D.RunService
    local C={bg=Color3.fromRGB(7,13,18),side=Color3.fromRGB(4,15,21),card=Color3.fromRGB(11,20,27),
        edge=Color3.fromRGB(128,148,157),cyan=Color3.fromRGB(0,222,232),text=Color3.fromRGB(240,245,248),
        muted=Color3.fromRGB(172,187,199),green=Color3.fromRGB(69,232,104),red=Color3.fromRGB(255,101,108),warning=Color3.fromRGB(255,199,75)}
    local v={mode='idle',preferences=D.preferences or{},localePairs={}}
    local function word(pt,en)v.localePairs[pt]=en;return pt end
    local function make(class,parent,p)
        local n=Instance.new(class);for k,value in pairs(p or{})do n[k]=value end;n.Parent=parent;return n
    end
    local function corner(n,r)make('UICorner',n,{CornerRadius=UDim.new(0,r)})end
    local function stroke(n,color,alpha)make('UIStroke',n,{Color=color or C.edge,Thickness=1,Transparency=alpha or 0,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})end
    local function box(parent,name,color,r)
        local n=make('Frame',parent,{Name=name,BackgroundColor3=color or C.card,BorderSizePixel=0});corner(n,r or 9);return n
    end
    local function label(parent,name,text,size,color,bold)
        return make('TextLabel',parent,{Name=name,Text=text or'',TextSize=size or 14,TextColor3=color or C.text,
            Font=bold and Enum.Font.GothamBold or Enum.Font.Gotham,BackgroundTransparency=1,
            TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center})
    end
    local function place(n,x,y,w,h)n.Position=UDim2.fromOffset(x,y);n.Size=UDim2.fromOffset(w,h)end
    local function button(parent,name,text)
        local n=make('TextButton',parent,{Name=name,Text=text or'',TextSize=13,Font=Enum.Font.GothamMedium,
            TextColor3=C.text,BackgroundColor3=C.card,BorderSizePixel=0,AutoButtonColor=false,Active=true});corner(n,7);return n
    end
    local function line(parent,x,y,w,h,rotation,color)
        local n=make('Frame',parent,{Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),Rotation=rotation or 0,
            BackgroundColor3=color or C.cyan,BorderSizePixel=0,Active=false});corner(n,2);return n
    end
    local function check(parent,x,y,color)
        local a=line(parent,x,y+9,9,3,45,color);local b=line(parent,x+5,y+5,16,3,-45,color);return{a,b}
    end
    local panel=box(gui,'Panel250',C.bg,12);stroke(panel,C.text,.12);panel.AnchorPoint=Vector2.new(.5,.5);panel.Position=UDim2.fromScale(.5,.5)
    local side=box(panel,'BrandPanel',C.side,12);side.ClipsDescendants=true
    local divider=line(panel,280,0,1,600,0,C.cyan);divider.BackgroundTransparency=.55
    local brand=box(side,'BrandMark',Color3.fromRGB(14,23,29),24);stroke(brand,C.edge,.12);place(brand,86,44,108,108)
    local mark=label(brand,'V','V',78,C.cyan,true);place(mark,0,-2,108,108);mark.TextXAlignment=Enum.TextXAlignment.Center
    local brandName=label(side,'BrandName','VYKRON HUB',27,C.text,true);place(brandName,18,174,244,37);brandName.TextXAlignment=Enum.TextXAlignment.Center
    line(side,70,223,140,2,0,C.cyan)
    local gameName=label(side,'Game',D.gameName or'ARISE CROSSOVER',15,C.muted,true);place(gameName,16,240,248,25);gameName.TextXAlignment=Enum.TextXAlignment.Center
    local art=box(side,'CyanGeometry',C.side,0);place(art,-35,280,350,215);art.ClipsDescendants=true
    for _,shape in ipairs({{-35,30,230,9,35},{80,90,330,11,-28},{-40,177,245,14,-32},{188,130,200,7,-48},{50,193,275,6,-28}})do
        local shard=line(art,shape[1],shape[2],shape[3],shape[4],shape[5],C.cyan)
        make('UIGradient',shard,{Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(.7,.15),NumberSequenceKeypoint.new(1,0)})})
    end
    local secure=box(side,'SecureConnection',C.side,17);stroke(secure,C.green,.2);place(secure,38,535,204,34)
    local secureText=label(secure,'Caption',word('Conexão protegida','Protected connection'),13,C.text,true);place(secureText,0,0,204,34);secureText.TextXAlignment=Enum.TextXAlignment.Center
    local header=box(panel,'Header',C.bg,0)
    local headerBrand=label(header,'Brand','VYKRON HUB',21,C.text,true)
    local headerGame=label(header,'Game',D.gameName or'ARISE CROSSOVER',12,C.muted,true)
    function v.setGame(name)gameName.Text=string.upper(tostring(name));headerGame.Text=gameName.Text end
    local localeButton=button(header,'Language','PT-BR');localeButton:SetAttribute('LoaderLanguageSelector',true);stroke(localeButton,C.edge,.25)
    local globe=box(localeButton,'Globe',C.card,12);globe.BackgroundTransparency=1;stroke(globe,C.text,.1);place(globe,10,12,18,18)
    line(globe,1,8,16,1,0,C.text);line(globe,8,1,1,16,0,C.text)
    local chevronA=line(localeButton,78,20,6,2,45,C.text);local chevronB=line(localeButton,82,20,6,2,-45,C.text)
    local close=button(header,'Close','');close.BackgroundTransparency=1
    line(close,11,20,23,2,45,C.text);line(close,11,20,23,2,-45,C.text)
    close.Activated:Connect(function()gui:Destroy()end)
    local headerRule=line(panel,280,63,680,1,0,C.edge);headerRule.BackgroundTransparency=.5
    local body=make('ScrollingFrame',panel,{Name='LoaderContent',BackgroundTransparency=1,BorderSizePixel=0,
        CanvasSize=UDim2.fromOffset(0,480),ScrollBarThickness=3,ScrollBarImageColor3=C.cyan,ScrollingDirection=Enum.ScrollingDirection.Y})
    local heading=label(body,'Heading',word('Conectando ao Vykron Hub','Connecting to Vykron Hub'),28,C.text,true)
    local status=label(body,'Status',word('Valide sua chave e prepare a interface do jogo.','Validate your key and prepare the game interface.'),14,C.muted);status.TextWrapped=true
    local keyRow=box(body,'KeyRow',C.card,9);stroke(keyRow,C.edge,.28)
    local keyTitle=label(keyRow,'Caption',word('Chave','Key'),13,C.text,true)
    local input=make('TextBox',keyRow,{Name='KeyInput',Text='',PlaceholderText=word('Cole sua chave','Paste your key'),
        TextColor3=C.text,PlaceholderColor3=C.muted,TextSize=14,Font=Enum.Font.Gotham,TextXAlignment=Enum.TextXAlignment.Left,
        BackgroundTransparency=1,ClearTextOnFocus=false})
    local mask=label(keyRow,'KeyMask','',14,C.text);mask.Active=false;mask.ZIndex=input.ZIndex+1
    mask.TextTruncate=Enum.TextTruncate.AtEnd
    local eye=button(keyRow,'ToggleKey','');eye.BackgroundTransparency=1
    local eyeRing=box(eye,'Eye',C.card,10);eyeRing.BackgroundTransparency=1;stroke(eyeRing,C.text,.1);place(eyeRing,8,15,25,15)
    local eyePupil=box(eyeRing,'Pupil',C.text,5);place(eyePupil,10,5,5,5)
    local slash=line(eye,7,21,29,2,-40,C.cyan)
    local submit=button(keyRow,'ValidateKey',word('Validar chave','Validate key'));stroke(submit,C.cyan,.35)
    local hideKey=v.preferences.hideKey~=false
    local function updateMask()
        input.TextTransparency=hideKey and 1 or 0;mask.Visible=hideKey and #input.Text>0
        mask.Text=string.rep('•',math.min(#input.Text,24));slash.Visible=hideKey
    end
    input:GetPropertyChangedSignal('Text'):Connect(updateMask)
    eye.Activated:Connect(function()hideKey=not hideKey;v.preferences.hideKey=hideKey;updateMask();if D.persist then pcall(D.persist,v.preferences)end end)
    updateMask()
    local download=box(body,'DownloadCard',C.bg,10);stroke(download,C.edge,.15)
    local downloadIcon=box(download,'DownloadIcon',C.card,8);stroke(downloadIcon,C.cyan,.1);place(downloadIcon,16,17,43,43)
    line(downloadIcon,20,8,3,21,0,C.cyan);line(downloadIcon,12,24,13,3,45,C.cyan);line(downloadIcon,20,24,13,3,-45,C.cyan)
    line(downloadIcon,10,34,25,2,0,C.cyan)
    local downloadTitle=label(download,'Title',word('Aguardando validação','Waiting for validation'),23,C.text,true)
    local downloadCaption=label(download,'Caption',word('Sua chave será conferida antes do download.','Your key will be checked before downloading.'),13,C.muted);downloadCaption.TextWrapped=true
    local percent=label(download,'Percent','—',33,C.cyan,true);percent.TextXAlignment=Enum.TextXAlignment.Right
    local rail=box(download,'ProgressTrack',Color3.fromRGB(49,63,73),6);rail.ClipsDescendants=true
    local fill=box(rail,'ProgressFill',C.cyan,6);fill.Size=UDim2.fromScale(0,1)
    local bytes=label(download,'Bytes','— / —',13,C.text,true)
    local speed=label(download,'Speed','— MB/s',13,C.text,true);speed.TextXAlignment=Enum.TextXAlignment.Right
    local steps={};local names={{'Chave','Key','Validar chave','Validate key'},{'Download','Download','Baixar arquivos','Download files'},{'Verificação','Verification','Conferir arquivos','Verify files'},{'Interface','Interface','Abrir interface','Open interface'}}
    local pending=word('Pendente','Pending');local complete=word('Concluído','Completed');local active=word('Em andamento','In progress')
    for i,spec in ipairs(names)do
        local cell=make('Frame',body,{Name='Stage'..i,BackgroundTransparency=1,BorderSizePixel=0})
        local dot=box(cell,'Dot',C.bg,18);stroke(dot,C.edge,0);local digit=label(dot,'Digit',tostring(i),16,C.muted,true);place(digit,0,0,34,34);digit.TextXAlignment=Enum.TextXAlignment.Center
        local ticks=check(dot,7,6,C.green);for _,n in ipairs(ticks)do n.Visible=false end
        local title=label(cell,'Title',word(spec[1],spec[2]),14,C.text,true);title.TextXAlignment=Enum.TextXAlignment.Center
        local description=label(cell,'Description',word(spec[3],spec[4]),12,C.muted);description.TextXAlignment=Enum.TextXAlignment.Center
        local state=label(cell,'State',pending,12,C.muted);state.TextXAlignment=Enum.TextXAlignment.Center
        local connector=line(body,0,0,1,2,0,C.edge)
        steps[i]={frame=cell,dot=dot,digit=digit,ticks=ticks,title=title,description=description,state=state,connector=connector}
    end
    local notice=label(body,'Notice','',12,C.muted);notice.TextWrapped=true
    function v.warning(message)notice.Text=message;notice.TextColor3=C.warning end
    local footer=box(panel,'Footer',C.bg,0);local footerRule=line(footer,20,0,100,1,0,C.edge);footerRule.BackgroundTransparency=.5
    local discord=button(footer,'Discord','Discord');discord.BackgroundTransparency=1;discord.TextColor3=C.cyan
    local getKey=button(footer,'GetKey',word('Obter chave','Get key'));getKey.BackgroundTransparency=1;getKey.TextColor3=C.cyan
    local help=button(footer,'Help',word('Ajuda','Help'));help.BackgroundTransparency=1;help.TextColor3=C.cyan
    local diagnostics=button(footer,'CopyDiagnostic',word('Copiar diagnóstico','Copy diagnostics'));diagnostics.Visible=false;diagnostics.TextColor3=C.cyan
    local invite='https://discord.gg/g8bEFs2Pee'
    local function openDiscord()
        local ok=pcall(function()D.GuiService:OpenBrowserWindow(invite)end)
        if not ok and D.copy then ok=pcall(D.copy,invite)end
        notice.Text=ok and word('Convite do Discord aberto ou copiado.','Discord invite opened or copied.')or word('Abra o Discord para obter sua chave.','Open Discord to get your key.')
    end
    discord.Activated:Connect(openDiscord);getKey.Activated:Connect(openDiscord)
    help.Activated:Connect(function()notice.Text=word('Aguarde a etapa atual. Se falhar, tente novamente ou copie o diagnóstico.','Wait for the current stage. If it fails, retry or copy diagnostics.');diagnostics.Visible=true;v.fit(true)end)
    diagnostics.Activated:Connect(function()if D.diagnostics then D.diagnostics(v)end end)
    local languageMenu=box(panel,'LanguageMenu',C.card,8);languageMenu.Visible=false;languageMenu.ZIndex=20;stroke(languageMenu,C.edge,.1)
    local pt=button(languageMenu,'Portuguese','Português (Brasil)');local en=button(languageMenu,'English','English');pt.ZIndex=21;en.ZIndex=21
    pt:SetAttribute('LoaderLanguageSelector',true);en:SetAttribute('LoaderLanguageSelector',true)
    place(pt,4,4,176,40);place(en,4,48,176,40)
    localeButton.Activated:Connect(function()languageMenu.Visible=not languageMenu.Visible end)
    pt.Activated:Connect(function()languageMenu.Visible=false;if v.locale then v.locale.set('PT')end end)
    en.Activated:Connect(function()languageMenu.Visible=false;if v.locale then v.locale.set('EN')end end)
    function v.languageChanged(language)localeButton.Text=language=='PT'and'     PT-BR' or'     EN';languageMenu.Visible=false end
    local lastW,lastH
    function v.fit(force)
        local viewport=D.viewport();if not viewport then return end
        local wide=viewport.X>=960 and viewport.Y>=500
        local w=math.min(wide and 960 or 680,math.max(280,viewport.X-24));local h=math.min(600,math.max(230,viewport.Y-24))
        local left=wide and 280 or 0;local bw=w-left;local pad=wide and 24 or 18;local inner=bw-pad*2
        if not force and lastW==w and lastH==h and v.wide==wide then return end;lastW,lastH=w,h;v.wide=wide
        v.geometry={width=w,height=h,bodyWidth=inner,wide=wide};panel.Size=UDim2.fromOffset(w,h);side.Visible=wide;divider.Visible=wide
        place(side,0,0,280,h);place(divider,280,0,1,h);place(secure,38,h-62,204,34)
        place(header,left,0,bw,64);place(headerBrand,pad,10,wide and 192 or math.max(110,bw-195),27);place(headerGame,pad+(wide and 202 or 0),wide and 14 or 37,175,18)
        headerBrand.TextSize=wide and 21 or 18;headerGame.TextSize=wide and 12 or 10
        place(localeButton,bw-153,11,96,42);place(close,bw-49,10,44,44)
        place(headerRule,left,63,bw,1);place(languageMenu,w-208,59,184,92)
        place(body,left,64,bw,h-118);place(footer,left,h-54,bw,54);place(footerRule,pad,0,inner,1)
        place(heading,pad,12,inner,38);heading.TextSize=wide and 28 or inner<400 and 20 or 25
        place(status,pad,52,inner,36);status.TextSize=wide and 14 or 12
        place(keyRow,pad,100,inner,48);keyTitle.Visible=inner>=460;place(keyTitle,14,0,62,48)
        local ix=keyTitle.Visible and 76 or 12;local actionWidth=inner<360 and 112 or 138
        place(input,ix,0,math.max(38,inner-ix-actionWidth-56),48);mask.Position=input.Position;mask.Size=input.Size
        place(eye,inner-actionWidth-48,2,44,44);place(submit,inner-actionWidth-6,5,actionWidth,38);submit.TextSize=inner<360 and 11 or 12
        place(download,pad,164,inner,160);place(downloadTitle,wide and 74 or 16,16,inner-(wide and 172 or 104),35)
        downloadTitle.TextSize=wide and 23 or 18;downloadIcon.Visible=wide
        place(percent,inner-92,16,76,40);percent.TextSize=wide and 33 or 27
        place(downloadCaption,wide and 74 or 16,52,inner-(wide and 94 or 32),30);downloadCaption.TextSize=wide and 13 or 11
        place(rail,16,96,inner-32,12);place(bytes,16,118,inner-122,27);place(speed,inner-110,118,94,27)
        bytes.TextSize=inner<360 and 11 or 13;speed.TextSize=inner<360 and 11 or 13
        local sw=inner/4
        for i,step in ipairs(steps)do
            place(step.frame,pad+(i-1)*sw,340,sw,107);place(step.dot,sw/2-17,0,34,34)
            place(step.title,0,43,sw,22);place(step.description,0,66,sw,18);place(step.state,0,85,sw,18)
            step.title.TextSize=wide and 14 or 11;step.description.Visible=inner>=460;step.state.TextSize=wide and 12 or 10
            if inner<460 then place(step.state,0,68,sw,22)end
            step.connector.Visible=i<4;place(step.connector,pad+(i-.5)*sw+20,356,sw-40,2)
        end
        place(notice,pad,449,inner,29)
        local y=8;place(discord,pad,y,76,40);place(getKey,pad+90,y,108,40);place(help,pad+210,y,60,40)
        place(diagnostics,math.max(pad,bw-178),y,160,40)
        if inner<460 and diagnostics.Visible then discord.Visible=false;getKey.Visible=false;help.Visible=false
        else discord.Visible=true;getKey.Visible=true;help.Visible=true end
    end
    local phaseIndex={idle=0,checking=1,download=2,integrity=3,opening=4,done=5}
    word('Preparando a transferência dos arquivos.','Preparing the file transfer.')
    word('Arquivo conferido. Preparando sua interface.','File verified. Preparing your interface.')
    word('A conexão está demorando. Tentando outra forma de download...','The connection is taking longer. Trying another download method...')
    local titles={idle=word('Aguardando validação','Waiting for validation'),checking=word('Validando sua chave','Validating your key'),download=word('Baixando arquivos','Downloading files'),integrity=word('Conferindo arquivos','Verifying files'),opening=word('Montando interface','Building interface'),done=word('Tudo pronto','Ready to go'),error=word('Não foi possível continuar','Unable to continue')}
    local descriptions={idle=word('Sua chave será conferida antes do download.','Your key will be checked before downloading.'),checking=word('Consultando o servidor de licenças.','Contacting the license server.'),download=word('Obtendo os arquivos necessários da hub.','Getting the required hub files.'),integrity=word('Verificando a integridade dos arquivos.','Checking file integrity.'),opening=word('Preparando os painéis e controles da hub.','Preparing the hub panels and controls.'),done=word('Interface carregada com sucesso.','Interface loaded successfully.'),error=word('Confira a mensagem acima e tente novamente.','Check the message above and try again.')}
    local animationPosition=0
    function v.setState(mode,message,fraction)
        v.mode=mode;v.fraction=fraction
        v.stage=phaseIndex[mode]or v.stage or 0
        downloadTitle.Text=titles[mode]or titles.checking;downloadCaption.Text=descriptions[mode]or descriptions.checking
        if message then status.Text=message end
        status.TextColor3=mode=='error'and C.red or C.muted;diagnostics.Visible=mode=='error'
        submit.Active=mode=='idle'or mode=='error';submit.AutoButtonColor=submit.Active
        if mode=='idle'then submit.Text=word('Validar chave','Validate key');submit.TextColor3=C.cyan
        elseif mode=='error'then submit.Text=word('Tentar novamente','Try again');submit.TextColor3=C.red
        elseif mode=='checking'then submit.Text=word('Validando...','Validating...');submit.TextColor3=C.muted
        else submit.Text=word('Chave validada','Key validated');submit.TextColor3=C.green end
        percent.Text=fraction and tostring(math.floor(math.clamp(fraction,0,1)*100))..'%'or'—'
        rail.Visible=mode~='error'
        if fraction then fill.Position=UDim2.fromScale(0,0);fill.Size=UDim2.fromScale(math.clamp(fraction,0,1),1)
        elseif mode=='idle'then fill.Size=UDim2.fromScale(0,1)end
        for i,step in ipairs(steps)do
            local done=v.stage>i;local current=v.stage==i and mode~='error'
            step.state.Text=done and complete or current and active or pending
            step.state.TextColor3=done and C.green or current and C.cyan or C.muted
            step.dot.UIStroke.Color=done and C.green or current and C.cyan or C.edge
            step.digit.Visible=not done;step.digit.TextColor3=current and C.cyan or C.muted
            for _,tick in ipairs(step.ticks)do tick.Visible=done end
            step.connector.BackgroundColor3=done and C.green or C.edge
        end
        lastW=nil;v.fit()
    end
    local function formatBytes(value)
        if type(value)~='number'then return'—'end
        return value>=1000000 and string.format('%.2f MB',value/1000000)or value>=1000 and string.format('%.1f KB',value/1000)or tostring(math.floor(value))..' B'
    end
    function v.progress(event,data)
        data=data or{}
        if event=='manifest'then v.startedAt=D.clock();v.setState('download',word('Preparando a transferência dos arquivos.','Preparing the file transfer.'))
        elseif event=='download'then
            local known=type(data.bytes)=='number'and type(data.total)=='number'and data.total>0
            v.setState('download',nil,known and data.bytes/data.total or nil)
            bytes.Text=formatBytes(data.bytes)..' / '..formatBytes(data.total)
            local elapsed=data.elapsed
            speed.Text=known and elapsed and elapsed>0 and formatBytes(data.bytes/elapsed)..'/s'or'— MB/s'
        elseif event=='integrity'then v.setState('integrity',nil,data.bytes and data.total and data.bytes/data.total or nil)
        elseif event=='cache'then
            v.setState('integrity',word('Arquivo em cache. Conferindo a versão autorizada.','Cached file. Verifying the authorized version.'))
            bytes.Text=word('Arquivo local','Local file')..' · '..formatBytes(data.total);speed.Text='— MB/s'
        elseif event=='complete'then v.setState('opening',word('Arquivo conferido. Preparando sua interface.','File verified. Preparing your interface.'))end
    end
    local heartbeat=RunService.Heartbeat:Connect(function(dt)
        if not gui.Parent or not gui.Enabled then return end
        v.fit()
        if v.fraction==nil and v.mode~='idle'and v.mode~='error'and v.mode~='done'then
            animationPosition=(animationPosition+(tonumber(dt)or .016)*.6)%1
            fill.Size=UDim2.fromScale(.24,1);fill.Position=UDim2.fromScale(animationPosition*1.24-.24,0)
        end
    end)
    gui.Destroying:Connect(function()heartbeat:Disconnect()end)
    v.panel=panel;v.side=side;v.input=input;v.mask=mask;v.eye=eye;v.button=submit;v.status=status;v.notice=notice;v.percent=percent
    v.bytes=bytes;v.speed=speed;v.track=rail;v.fill=fill;v.steps=steps;v.languageButton=localeButton;v.languageMenu=languageMenu;v.portuguese=pt;v.english=en;v.diagnostics=diagnostics;v.colors=C
    v.setState('idle');return v
end
