extends RefCounted
const V=preload("res://scripts/poker_view.gd")
const ENTRY=Rect2(700,625,505,55)
const BACK=Rect2(150,825,350,55)
const CONFIRM=Rect2(760,660,430,60)
const CANCEL=Rect2(250,660,430,60)
const LEGACY_FILES=["hellatro_run.cfg","hellatro_run.cfg.tmp","hellatro_run.cfg.before-families","hellatro_profile.cfg","hellatro_training.cfg","settings.cfg","radio.cfg","collection.json"]
var pending=-1
var message=""
var backup=""

static func legacy_root() -> String:
    return OS.get_user_data_dir().get_base_dir().path_join("DOOM- Hell Deck")
static func row(index: int) -> Rect2:return Rect2(150,260+index*135,1140,115)
func show(g) -> void:
    pending=-1;message="";backup="";g.frontend.saves_open=true;g.ui_help.reset()
func close(g) -> void:
    g.frontend.saves_open=false;pending=-1;g.ui_help.reset()
func title(index: int) -> String:
    return ["DELETE POKER RUN","DELETE MONSTER COMBOS RUN","RESET LEGACY HELLATRO"][index]
func detail(index: int) -> String:
    return ["Remove the current Poker run. Keep high scores, settings and skins.","Remove the current Monster Combos run. Keep coins, unlocks and high scores.","Fresh start for your old Hellatro EXE: reset its run, profile and settings. Ogre & Odds stays separate."][index]
func paths(g,index: int) -> Dictionary:
    if index==2:return {"root":legacy_root(),"files":LEGACY_FILES}
    var path=ProjectSettings.globalize_path(g.poker.path if index==0 else g.hell_meld.run.path)
    return {"root":path.get_base_dir(),"files":[path.get_file(),path.get_file()+".tmp"]}
# Move only named save files. Never recursively erase a user-data directory.
# If a move fails, put every file already moved back before reporting failure.
static func archive(folder: String,names: Array) -> Dictionary:
    var files=[]
    for name in names:
        if str(name).get_file()!=name or name in [".",".."]:return {"ok":false,"message":"Invalid save filename."}
        var path=folder.path_join(name)
        if DirAccess.dir_exists_absolute(path):return {"ok":false,"message":"A save path is a folder. Nothing was changed."}
        if FileAccess.file_exists(path):files.append(name)
    if files.is_empty():return {"ok":true,"message":"No saved data found. Already clean.","backup":""}
    var stamp=Time.get_datetime_string_from_system().replace(":","-")+"-"+str(Time.get_ticks_usec())
    var destination=folder.path_join("save-backups").path_join(stamp)
    if DirAccess.make_dir_recursive_absolute(destination)!=OK:return {"ok":false,"message":"Could not create a backup. Nothing was changed."}
    var moved=[]
    for name in files:
        if DirAccess.rename_absolute(folder.path_join(name),destination.path_join(name))!=OK:
            var restored=true
            for previous in moved:
                if DirAccess.rename_absolute(destination.path_join(previous),folder.path_join(previous))!=OK:restored=false
            return {"ok":false,"message":"Reset failed. Original files restored." if restored else "Reset interrupted. Some files remain in the backup folder.","backup":destination}
        moved.append(name)
    return {"ok":true,"message":"Reset complete. Previous files are safely backed up.","backup":destination}
func execute(g,index: int) -> Dictionary:
    var target=paths(g,index)
    var result=archive(target.root,target.files)
    if result.ok and index==0:
        # Prevent closing the game from writing the discarded in-memory run back.
        var p=g.poker
        p.phase="";p.alive=false;p._available=0;p.pending={};p.result={};p.sound_cues.clear()
        p.selected.clear();p.confirm_new=false;p.help_open=false
    elif result.ok and index==1:
        var m=g.hell_meld
        m.run.enabled=false;m.run.alive=false;m.run.last_hash=0
        m.finished=true;m.round_over=true
    message=result.message;backup=result.get("backup","");pending=-1
    g.ui_help.reset()
    return result
func handle(g,event: InputEvent) -> void:
    if event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_ESCAPE:
        if pending>=0:pending=-1
        else:close(g)
    elif event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:click(g,event.position)
func click(g,point: Vector2) -> void:
    if pending>=0:
        if CANCEL.has_point(point):pending=-1
        elif CONFIRM.has_point(point):execute(g,pending)
        return
    if BACK.has_point(point):close(g);return
    if Rect2(530,825,350,55).has_point(point):OS.shell_open(OS.get_user_data_dir());return
    if Rect2(910,825,380,55).has_point(point):
        var folder=backup if not backup.is_empty() else legacy_root()
        if DirAccess.dir_exists_absolute(folder):OS.shell_open(folder)
        else:message="No legacy Hellatro folder found."
        return
    for i in 3:
        if row(i).has_point(point):pending=i;message="";return
func draw(g) -> void:
    g.draw_menu_backdrop();g.draw_rect(Rect2(0,0,1440,940),Color(0.01,0.025,0.03,0.85))
    V.panel(g,Rect2(110,90,1220,815),Color("86bdb4"))
    V.centered(g,Vector2(720,160),"SAVES & REPAIR",40,V.GOLD,1100)
    V.centered(g,Vector2(720,205),"Save files live outside the EXE. Each reset keeps a backup.",23,V.MUTED,1100)
    for i in 3:
        var box=row(i);var tint=V.CYAN if i<2 else V.RED
        V.UI.panel(g,box,Color("1b3035"),tint.darkened(0.35))
        V.text(g,box.position+Vector2(22,35),title(i),27,tint)
        V.blurb(g,detail(i),box.position+Vector2(22,70),900,19,V.INK,2)
        g.button(Rect2(box.end-Vector2(150,77),Vector2(125,48)),"RESET")
    if not message.is_empty():V.blurb(g,message,Vector2(160,715),1110,22,V.GOLD,2)
    elif pending<0:V.blurb(g,"For the old Hellatro, close its EXE first, reset its legacy data, then launch it again. Old builds and game assets are kept.",Vector2(160,715),1100,21,V.MUTED,3)
    g.button(BACK,"BACK")
    g.button(Rect2(530,825,350,55),"OPEN SAVE FOLDER")
    g.button(Rect2(910,825,380,55),"OPEN BACKUP" if not backup.is_empty() else "HELLATRO FOLDER")
    if pending<0:return
    g.draw_rect(Rect2(0,0,1440,940),Color(0,0,0,0.88))
    V.panel(g,Rect2(200,225,1040,535),V.RED)
    V.centered(g,Vector2(720,295),title(pending)+"?",32,V.GOLD,970)
    V.blurb(g,detail(pending),Vector2(250,350),920,24,V.INK,3)
    V.blurb(g,"The selected files move into a dated save-backups folder. You can restore them later. Close any other copy of the game first.",Vector2(250,455),920,22,V.MUTED,3)
    V.blurb(g,paths(g,pending).root,Vector2(250,570),920,17,V.MUTED,3)
    g.button(CANCEL,"CANCEL")
    g.button(CONFIRM,"BACK UP & RESET")
