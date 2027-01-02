import Accelerate
import AppKit
import AVFoundation
let W=1080,H=1920
func color(_ n:Int)->NSColor { NSColor(srgbRed:CGFloat(n>>16)/255,green:CGFloat(n>>8&255)/255,blue:CGFloat(n&255)/255,alpha:1) }
let paper=color(0xf5efdf),red=color(0x902639),blue=color(0x192942)
let base = URL(fileURLWithPath:#filePath).deletingLastPathComponent()
let output = URL(fileURLWithPath:ProcessInfo.processInfo.environment["FILM_OUTPUT"] ?? base.path)
func font(_ path:String)->NSFont {
 let g=CGFont(CGDataProvider(url:base.appendingPathComponent("assets/"+path) as CFURL)!)!
 return CTFontCreateWithGraphicsFont(g,180,nil,nil) as NSFont
}
let big=font("oks-free.otf"),small=font("cygre.ttf")
let nauryz=font("NAURYZREDKEDS.ttf"), coral=color(0xff796d)
func img(_ s:String)->NSImage { NSImage(contentsOfFile:base.appendingPathComponent(s).path)! }
let girls=[img("left.png"),img("right.png")]
let pointing=[img("left-point.png"),img("right-point.png")]
func pair(_ people:[NSImage],_ gap:Double,_ h:Double){
 let w=h*2/3
 for (i,p) in people.enumerated(){
   group(i==0 ? -gap/2 : gap/2,0){
     stickerShadow()
     p.draw(in:NSMakeRect(-w/2,-h/2,w,h))
   }
 }
}
let logos=(0..<6).map { img("assets/logo-\($0).svg") }
var c:CGContext {NSGraphicsContext.current!.cgContext}
func group(_ x:Double,_ y:Double,_ angle:Double=0,_ scale:Double=1,_ draw:()->Void){
 c.saveGState();c.translateBy(x:x,y:y);c.rotate(by:angle);c.scaleBy(x:scale,y:scale);draw();c.restoreGState()
}
func rect(_ x:Double,_ y:Double,_ w:Double,_ h:Double,_ col:NSColor){col.setFill();NSMakeRect(x,y,w,h).fill()}
func word(_ s:String,_ x:Double,_ y:Double,_ w:Double,_ h:Double,_ col:NSColor,_ f:NSFont=big){
 let a=NSAttributedString(string:s,attributes:[.font:f,.foregroundColor:col])
 let line=CTLineCreateWithAttributedString(a)
 let b=CTLineGetBoundsWithOptions(line,.useGlyphPathBounds)
 group(x,y){c.scaleBy(x:w/b.width,y:h/b.height);c.textMatrix = .identity;c.textPosition=CGPoint(x:-b.midX,y:-b.midY);CTLineDraw(line,c)}
}
func ease(_ v:Double)->Double {let p=max(0,min(1,v));return 1-pow(1-p,3)}
let requests = [
 "Сделайте вот это, вот это и ещё вон то. А что именно? Мы сами пока не знаем.",
 "Можно логотип побольше? Ещё. Стоп. А теперь чуть меньше, чем в начале.",
 "Хотим что-нибудь э-э-э… Ну, вы поняли. Покажите варианты, мы узнаем.",
 "Давайте всё на один экран. И побольше воздуха. Текст сокращать нельзя.",
 "А можно на вчера? ТЗ пришлём завтра. Или давайте вы сами придумаете?",
 "Нам нравится второй вариант. Только цвет из пятого. И шрифт из первого.",
 "Сделайте поярче, но поспокойнее. Добавьте красный. Только не красный.",
 "Нужно как у них, но чтобы вообще не похоже. И ещё немного волшебства.",
 "А давайте вернём как было? Нет, не так. Как было до того, как было.",
 "Последняя маленькая правка. А если поменять вообще всё? Успеете к обеду?"
].map { str -> CTLine in
 let a=NSAttributedString(string:str+"           ",attributes:[.font:CTFontCreateCopyWithAttributes(small,24,nil,nil) as NSFont,.foregroundColor:paper])
 return CTLineCreateWithAttributedString(a)
}
func briefing(_ t:Double){
 let fade=ease((t-1.22)/0.58)
 c.saveGState()
 c.textMatrix = .identity
 for i in 0..<62 {
   let line=requests[i%requests.count]
   let width=CTLineGetTypographicBounds(line,nil,nil,nil)
   let speed=Double(95+(i*47)%180)
   let travel=(speed*t+52*t*t/(1+t))*(i%2==0 ? 1 : -1)
   var x=(Double(i*379)+travel).truncatingRemainder(dividingBy:width)
   if x>0 {x-=width}
   c.setAlpha((i%5==1 ? 0.90:0.59)*(1-0.77*fade))
   while x<1080 {
     c.textPosition=CGPoint(x:x,y:Double(i*32)-5)
     CTLineDraw(line,c)
     x+=width
   }
 }
 c.restoreGState()
}
func stickerShadow(){c.setShadow(offset:CGSize(width:7,height:-13),blur:13,color:blue.withAlphaComponent(0.32).cgColor)}
func reaction(_ elapsed:Double){
 // Pull the top to its resting height, then release the bottom edge.
 let u=max(0,min(1,(elapsed-0.30)/0.42))
 let pull=u*u*(3-2*u)
 let t=max(0,elapsed-1.30)
 let damp=exp(-5.4*t)
 let spring=1-damp*(cos(12*t)+0.45*sin(12*t))
 let width=1080-540*spring
 let top=720+580*pull+40*damp*sin(13*t)
 let bottom=850*min(1,spring)+390*max(0,spring-1)
 let tilt=0.16*exp(-3.5*t)*sin(15*t)
 func drop(_ x:Double,_ y:Double,_ delay:Double,_ size:Double,_ drift:Double){
   let age=elapsed-delay
   if age<=0 || age>=1.55 {return}
   let distance=116*pow(age/1.35,2)
   let r=size*ease(age/0.25)*(1-ease((age-1.25)/0.3))
   group(x+drift*distance,-y-distance,0,r){
     c.move(to:CGPoint(x:0,y:2.1))
     c.addCurve(to:CGPoint(x:0,y:-1),control1:CGPoint(x:-0.28,y:1.05),control2:CGPoint(x:-2.1,y:-0.92))
     c.addCurve(to:CGPoint(x:0,y:2.1),control1:CGPoint(x:2.1,y:-0.92),control2:CGPoint(x:0.28,y:1.05))
     c.closePath()
     c.setFillColor(color(0x91dcff).cgColor)
     c.setStrokeColor(blue.cgColor);c.setLineWidth(0.13);c.setLineJoin(.round);c.drawPath(using:.fillStroke)
     c.setFillColor(NSColor.white.cgColor)
     c.fillEllipse(in:CGRect(x:-0.51,y:-0.38,width:0.32,height:0.76))
   }
 }
 group(540,(top+bottom)/2,tilt){
   c.scaleBy(x:width/1536,y:(top-bottom)/1360)
   pair(girls,685,1360)
   c.translateBy(x:-768,y:680)
   drop(294,223,0.06,16,0.15)
   drop(558,245,0.51,11,-0.17)
   drop(1220,205,0.23,16,-0.16)
   drop(996,220,0.66,11,0.17)
 }
}

func typeIn(_ text:String,_ y:Double,_ w:Double,_ h:Double,_ col:NSColor,_ age:Double,_ punch:Bool=false){
 if age<0{return}
 let line=CTLineCreateWithAttributedString(NSAttributedString(string:text,attributes:[.font:big]))
 let b=CTLineGetBoundsWithOptions(line,.useGlyphPathBounds)
 let drift=sin(age*3.1)*0.018
 let zoom=punch ? 1+1.65*pow(max(0,1-age/0.38),3):1
 group(540,y+9*sin(age*4),drift,zoom*(1+0.022*sin(age*4))){
 c.scaleBy(x:w/b.width,y:h/b.height)
 for run in CTLineGetGlyphRuns(line) as! [CTRun] {
 let n=CTRunGetGlyphCount(run)
 for i in 0..<n {
 var g=CGGlyph(),p=CGPoint.zero
 let range=CFRangeMake(i,1)
 CTRunGetGlyphs(run,range,&g);CTRunGetPositions(run,range,&p)
 guard let path=CTFontCreatePathForGlyph(big,g,nil) else {continue}
 let box=path.boundingBoxOfPath
 let a=age-Double(i)*min(0.055,0.31/Double(n))
 if a<0 {continue}
 let side=i%2==0 ? 1.0 : -1.0
 let q=1-ease(a/0.41)
 let spring=sin(a*18)*exp(-a*6)
 let dy=side*q*115+spring*17+2.6*sin(age*5+Double(i)*0.8)
 group(p.x+box.midX-b.midX,box.midY-b.midY+dy,side*(q*0.88+spring*0.13)){
 c.scaleBy(x:max(0.035,1-q*1.1+spring*0.15),y:1+spring*0.12)
 c.translateBy(x:-box.midX,y:-box.midY)
 for d in [6.0,3.0,0.0]{
 group(-d*0.52,-d){
 c.setFillColor((d==0 ? col : (col==paper ? color(0x8992a2):color(0x501d2d))).cgColor)
 c.addPath(path);c.fillPath()
 }
 }
 }
 }
 }
 }
}
// Device geometry uses the same coordinate system as the animated screen.
func phone(_ time:Double,_ reveal:Double){
 let black=color(0x16141a)
 func panel(_ x:Double,_ y:Double,_ w:Double,_ h:Double,_ r:Double,_ tint:NSColor){
   tint.setFill()
   NSBezierPath(roundedRect:NSMakeRect(x,y,w,h),xRadius:r,yRadius:r).fill()
 }
 panel(-102,-92,1284,2108,194,paper)
 panel(-85,-74,1250,2072,179,black)
 panel(-73,-61,1225,2045,165,color(0xb5906d))
 panel(-73,-40,1225,2024,165,paper)
 for (x,y,h) in [(-97.0,1420.0,110.0),(-97,1190,170),(1140,1280,212)]{
   panel(x,y,38,h,17,black)
   panel(x+9,y+12,20,h-24,9,red)
 }
 var seed:UInt64=235
 func rand()->Double{seed=seed &* 6364136223846793005 &+ 1;return Double(seed>>32)/4294967296}
 c.saveGState()
 NSBezierPath(roundedRect:NSMakeRect(-73,-61,1225,2045),xRadius:165,yRadius:165).addClip()
 black.withAlphaComponent(0.39).setFill()
 for _ in 0..<5400{
   let x=rand()*1225-73,y=rand()*2045-61
   if x>0 && x<1080 && y>0 && y<1920 {continue}
   c.fillEllipse(in:NSMakeRect(x,y,rand()*4+1,rand()*4+1))
 }
 c.restoreGState()
 for i in 0..<3 {
   group(-49,410+Double(i)*24,0.65){panel(-11,-3,27,6,3,black)}
 }
 panel(-18,-18,1116,1956,140,black)
 group(0,0){
   NSBezierPath(roundedRect:NSMakeRect(0,0,1080,1920),xRadius:122*reveal,yRadius:122*reveal).addClip()
   rect(0,0,1080,1920,blue)
   scene(time)
   c.setAlpha(reveal)
   panel(407,1838,266,59,30,black)
   panel(607,1850,34,34,17,color(0x42546d))
   panel(614,1868,10,10,5,paper)
   panel(377,24,326,12,6,paper)
 }
}
func device(_ time:Double,_ d:Double){
 group(540,960,-0.115*d,1-0.395*d){
   c.translateBy(x:-540,y:-960)
   phone(time,d)
 }
}
func previousFrame(_ index:Int)->NSImage{
 let b=NSBitmapImageRep(bitmapDataPlanes:nil,pixelsWide:270,pixelsHigh:480,bitsPerSample:8,samplesPerPixel:4,hasAlpha:true,isPlanar:false,colorSpaceName:.deviceRGB,bytesPerRow:0,bitsPerPixel:0)!
 NSGraphicsContext.saveGraphicsState()
 NSGraphicsContext.current=NSGraphicsContext(bitmapImageRep:b)
 group(0,0,0,0.25){if index==1 {rect(0,0,1080,1920,paper); device(7.09,1)} else {rect(0,0,1080,1920,fields[index]);scene(source[index+1]-0.01)}}
 NSGraphicsContext.restoreGraphicsState()
 var buf=vImage_Buffer(data:b.bitmapData!,height:480,width:270,rowBytes:b.bytesPerRow)
 var tmp=vImage_Buffer()
 vImageBuffer_Init(&tmp,480,270,32,0)
 defer{free(tmp.data)}
 for _ in 0..<2{
   vImageBoxConvolve_ARGB8888(&buf,&tmp,nil,0,0,9,9,nil,vImage_Flags(kvImageEdgeExtend))
   vImageBoxConvolve_ARGB8888(&tmp,&buf,nil,0,0,9,9,nil,vImage_Flags(kvImageEdgeExtend))
 }
 let cg=b.cgImage!
 return NSImage(cgImage:cg,size:NSMakeSize(1080,1920))
}

func speech(_ x:Double,_ side:Double,_ age:Double){
 guard age>0.025 else{return}
 let p=min(1,age/0.32)
 let scale=p*p*(3-2*p)
 group(x,1355+6*sin(6*age),side*0.055,scale){
   let shape=NSBezierPath()
   shape.move(to:NSPoint(x:-50,y:-55))
   shape.line(to:NSPoint(x:side*53,y:-157))
   shape.line(to:NSPoint(x:55,y:-55))
   shape.close()
   for (x,y,w,h) in [(-116.0,4.0,141.0,144.0),(-61,42,164,141),(34,48,162,154),(110,8,145,146),(69,-32,169,126),(-49,-37,177,128),(0,0,290,152)]{
     shape.appendOval(in:NSMakeRect(x-w/2,y-h/2,w,h))
   }
   shape.lineJoinStyle = .round
   group(0,0){stickerShadow();NSColor.white.set();shape.lineWidth=28;shape.stroke();shape.fill()}
   blue.set();shape.lineWidth=8;shape.stroke()
   paper.setFill();shape.fill()
   word("ОНА",0,6,230,110,blue)
   group(0,0){
     shape.addClip()
     var seed:UInt64=123
     func rand()->Double{seed=seed &* 6364136223846793005 &+ 1;return Double(seed>>32)/4294967296}
     for i in 0..<1500{
       (i%3==0 ? paper:blue).withAlphaComponent(0.28).setFill()
       c.fillEllipse(in:NSMakeRect(rand()*380-190,rand()*300-160,rand()*2.5+0.6,2))
     }
   }
 }
}
func scene(_ time:Double){
 if time>=2.8 && time<4.5 {
   briefing(time-2.8)
   reaction(time-2.8)
   return
 }
 let t=time<2.8 ? time : max(2.8,time-1.7)
 func e(_ start:Double,_ d:Double=0.5)->Double{ease((t-start)/d)}
 let dark=t>=2.8 && t<5.4
 if t<5.4 {
 if dark {
   briefing(time-2.8)
   reaction(time-2.8)
 } else if t>0.53 {
   let pop=e(0.53,0.54)
   let h=880.0
   group(540,1035+7*sin(t*5),0.17*(1-pop)-0.035+0.021*sin(t*4),pop*(1+0.014*sin(t*5))){
     pair(girls,413,h)
   }
 }
 if !dark{
 typeIn("ВАМ",1660,650,282,red,t,true)
 typeIn("СТРАШНО?",412,938,310,blue,t-0.31)
 }else{
 typeIn("НАМ",1490,690,300,paper,t-2.8,true)
 typeIn("ТОЖЕ.",578,902,376,paper,t-3.02)
 }
 }else if t<8.4{
 // Continuous camera track with a shallow pullback between portraits.
 func smooth(_ start:Double,_ length:Double)->Double{
   let x=min(1,max(0,(t-start)/length))
   return x*x*(3-2*x)
 }
 let push=smooth(6.15,0.65)*(1-smooth(7.85,0.54))
 let pan=smooth(6.83,0.91)
 let zoom=1+push*(0.21-0.09*sin(.pi*pan))
 let faceX=473+134*pan
 let faceY=1090.0
 let lift=smooth(6.05,0.45)
 group(540,960,0,zoom){
   c.translateBy(x:-540-(faceX-540)*push,y:-960-(faceY-960)*push)
   group(0,420*lift){
   c.setAlpha(1-lift)
   typeIn("А КТО",1660,838,272,blue,t-5.4,true)
   typeIn("ЭТО СДЕЛАЕТ?",1347,938,218,red,t-5.6)
   }
   group(510,584-1150*(1-e(5.79,0.4)),0.012*sin(t*6)){
     pair(pointing,614,1040)
   }
   speech(308,1,t-6.32)
   speech(772,-1,t-7.12)
 }
 }else if t<11{
 let a=t-8.4
 typeIn("НУ,",1450,490,320,blue,a,true)
 typeIn("МЫ,",984,814,410,red,a-0.65,true)
 typeIn("НАВЕРНОЕ.",546,930,268,blue,a-1.3)
 }else if t<17.4{
 if t<14.4 {
 typeIn("МЫ ГОТОВЫ",1550,825,203,paper,t-11)
 typeIn("РАСКРУТИТЬ",1240,930,222,paper,t-11.34)
 let spin=e(11.76,1.52)
 group(540,656,2 * .pi * (1-spin)+0.04*sin(t*5),0.01+0.74*e(11.76,0.87)+0.25*e(12.82,0.42)){
   word("ЛЮБУЮ",0,149,895,220,coral,nauryz)
   word("ИДЕЮ.",0,-141,894,260,coral,nauryz)
 }
 }else{
 typeIn("ДАЖЕ ЕСЛИ",1640,855,212,paper,t-14.4,true)
 typeIn("ЗАМЫСЕЛ",1345,834,221,paper,t-14.66)
 for (index,letter) in "СТРАННЫЙ".enumerated(){
   let i=Double(index)
   let age=t-14.62-i*0.15
   let x=135*i
   let impact=age-0.58
   let landed=max(0,impact)
   let spring=exp(-10*landed)*sin(23*landed)
   let step=(176+98*i)*ease(age/0.38)-14*spring
   rect(x,0,135.5,step,paper)
   if age<0.24 {continue}
   let fall=min(1,(age-0.24)/0.34)
   let lift=165*(1-fall*fall)+max(0,72*spring)
   let h=(letter=="Й" ? 188.0:156.0)*(1-0.22*spring)
   let w=(letter=="Ы" ? 115.0:101.0)*(1+0.12*spring)
   group(x+67.5,step+lift+h/2+19,(index%2==0 ? 1.0:-1.0)*(0.58*(1-fall)+0.13*spring),ease(fall*2)){
     word(String(letter),4,-5,w,h,blue)
     word(String(letter),0,0,w,h,paper)
   }
 }
 }
 }else{
 let jump=e(18,0.36)-e(18.65,0.44),kick=e(18.33,0.22)-e(18.58,0.34),hit=e(18.47,0.22),back=e(18.81,0.62)
 group(540,1010,0,(1.26+0.025*sin(t*5))*e(17.4)){
 func part(_ i:Int){logos[i].draw(in:NSMakeRect(-326.5,-98.5,653,197))}
 part(0)
 group(12*kick,34*jump,0.18*jump){part(1);group(-8,5,1.8*kick){group(8,-5){part(2)}}}
 if hit==0 {part(3)}
 group(14*(1-hit),4*(1-hit)){part(4)}
 group(-15*(1-hit)+93*(hit-back),-4*(1-hit)+54*(hit-back),0.3*(hit-back)){part(5)}
 }
 if t>19 {word("ДИЗАЙНЕРЫ ОТ А ДО Я",540,728,680*e(19),54,blue,small)}
 }
}
// Quarter-second subdivisions on a 120 bpm visual grid.
let cuts=[0.0,1,4,6.5,8.5,11,13.5,16]
let source=[0.0,2.8,7.1,10.1,12.7,16.1,19.1,22.7]
let fields=[paper,blue,paper,paper,blue,red,paper]
let ghosts=(0..<6).map(previousFrame)
let strengths=[0.0,0.16,0.32,0.36,0.18,0.22,0.19]
func play(_ seconds:Double){
 let k=seconds>=3.22 && seconds<4 ? 2 : min(6,cuts.lastIndex(where:{$0<=seconds+0.18}) ?? 0)
 let age=seconds-cuts[k]
 let progress=max(0,age)/(cuts[k+1]-cuts[k])
 let time=source[k]+(source[k+1]-source[k])*progress
 func ramp(_ start:Double,_ length:Double)->Double{
   let x=min(1,max(0,(age-start)/length))
   return x*x*(3-2*x)
 }
 let depth=ramp(-0.18,0.59)
 let blur=ramp(0.06,0.39)
 func background(_ index:Int,_ elapsed:Double){
   rect(0,0,1080,1920,fields[index])
   if index>0 {
     group(540,960,0.035*sin(elapsed*2),1.04+elapsed*0.095){
       ghosts[index-1].draw(in:NSMakeRect(-540,-960,1080,1920),from:.zero,operation:.sourceOver,fraction:strengths[index])
     }
   }
 }
 if k==2 {
   // Pull back, hold the phone, then dissolve it into the defocused layer.
   let reveal=ramp(-0.78,0.61)
   let dissolve=ramp(-0.09,0.45)
   rect(0,0,1080,1920,paper)
   group(540,960,0.018*sin(age*2),1+0.04*max(0,age)){
     ghosts[1].draw(in:NSMakeRect(-540,-960,1080,1920),from:.zero,operation:.sourceOver,fraction:strengths[2]*dissolve)
   }
   if dissolve<1 {
     group(0,0){
       c.setAlpha(1-dissolve)
       c.beginTransparencyLayer(auxiliaryInfo:nil)
       device(min(7.099,7.1+age*4.3/3),reveal)
       c.endTransparencyLayer()
     }
   }
 } else {
   background(k,age)
   if k>0 && blur<1 {
     group(0,0){
       c.setAlpha(1-ramp(-0.18,0.43))
       c.beginTransparencyLayer(auxiliaryInfo:nil)
       background(k-1,cuts[k]-cuts[k-1]+age)
       c.endTransparencyLayer()
     }
     group(540,960-(k==6 ? 680*depth:0),0,1-0.68*depth){
       c.translateBy(x:-540,y:-960)
       c.setAlpha(1-blur)
       c.beginTransparencyLayer(auxiliaryInfo:nil)
       let oldTime=source[k]+min(-0.0001,age*(source[k]-source[k-1])/(cuts[k]-cuts[k-1]))
       scene(oldTime)
       c.endTransparencyLayer()
     }
   }
 }
 if k==0 {scene(time);return}
 if age>0 {
   let enter=ramp(0,0.32)
   group(540,960,0,1+(k==1 ? 0 : 0.20)*(1-enter)){
     c.translateBy(x:-540,y:-960)
     c.setAlpha(enter)
     c.beginTransparencyLayer(auxiliaryInfo:nil)
     scene(time)
     c.endTransparencyLayer()
   }
 }
}
// Retiming by shot keeps the phone reveal and face-to-face pan readable.
let beats=[0,26,81,103,170,217,278,345,405]
let marks=[0.0,1,3.22,4,6.5,8.5,11,13.5,16]
func renderFrame(_ frame:Int){
 let i=min(beats.count-2,beats.lastIndex(where:{$0<=frame}) ?? 0)
 let p=Double(frame-beats[i])/Double(beats[i+1]-beats[i])
 play(marks[i]+(marks[i+1]-marks[i])*p)
}
if CommandLine.arguments.count>1 {
 let b=NSBitmapImageRep(bitmapDataPlanes:nil,pixelsWide:900,pixelsHigh:640,bitsPerSample:8,samplesPerPixel:4,hasAlpha:true,isPlanar:false,colorSpaceName:.deviceRGB,bytesPerRow:0,bitsPerPixel:0)!
 NSGraphicsContext.current=NSGraphicsContext(bitmapImageRep:b)
 for (i,t) in [20,31,42,60,78,100,115,130,148,169].enumerated(){
 group(Double(i%5)*180,i<5 ? 320:0,0,1.0/6){c.clip(to:NSMakeRect(0,0,1080,1920));renderFrame(t)}
 }
 try! b.representation(using:.png,properties:[:])!.write(to:output.appendingPathComponent("stills.png"))
 exit(0)
}
let url=FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString+".mp4")
let writer=try AVAssetWriter(outputURL:url,fileType:.mp4)
let input=AVAssetWriterInput(mediaType:.video,outputSettings:[AVVideoCodecKey:AVVideoCodecType.h264,AVVideoWidthKey:W,AVVideoHeightKey:H,AVVideoCompressionPropertiesKey:[AVVideoAverageBitRateKey:10000000]])
let adapter=AVAssetWriterInputPixelBufferAdaptor(assetWriterInput:input,sourcePixelBufferAttributes:[kCVPixelBufferPixelFormatTypeKey as String:kCVPixelFormatType_32BGRA,kCVPixelBufferWidthKey as String:W,kCVPixelBufferHeightKey as String:H])
writer.add(input)
guard writer.startWriting() else {fatalError("\(String(describing:writer.error))")}
writer.startSession(atSourceTime:.zero)
for i in 0..<beats.last! {
 while !input.isReadyForMoreMediaData {if writer.status == .failed {fatalError("\(String(describing:writer.error))")};Thread.sleep(forTimeInterval:0.005)}
 autoreleasepool{
 var pixel:CVPixelBuffer?
 CVPixelBufferPoolCreatePixelBuffer(nil,adapter.pixelBufferPool!,&pixel)
 let p=pixel!
 CVPixelBufferLockBaseAddress(p,[])
 let ctx=CGContext(data:CVPixelBufferGetBaseAddress(p),width:W,height:H,bitsPerComponent:8,bytesPerRow:CVPixelBufferGetBytesPerRow(p),space:CGColorSpaceCreateDeviceRGB(),bitmapInfo:CGBitmapInfo.byteOrder32Little.rawValue | CGImageAlphaInfo.premultipliedFirst.rawValue)!
 NSGraphicsContext.current=NSGraphicsContext(cgContext:ctx,flipped:false)
 renderFrame(i)
 NSGraphicsContext.current=nil
 CVPixelBufferUnlockBaseAddress(p,[])
 precondition(adapter.append(p,withPresentationTime:CMTime(value:Int64(i),timescale:30)))
 }
}
input.markAsFinished()
let sem=DispatchSemaphore(value:0)
writer.finishWriting{sem.signal()}
sem.wait()
print(writer.status.rawValue,String(describing:writer.error))

// Sound cues follow the same shot markers as the animation.
let rate=48000
let length=beats.last!*rate/30
var channels=Array(repeating:Array(repeating:0.0,count:length),count:2)
var rng:UInt64=81
func noise()->Double{
 rng=rng &* 6364136223846793005 &+ 1
 return Double(rng>>32)/2147483648-1
}
func at(_ stamp:Double)->Double{
 let i=min(marks.count-2,marks.lastIndex(where:{$0<=stamp}) ?? 0)
 let p=(stamp-marks[i])/(marks[i+1]-marks[i])
 return (Double(beats[i])+p*Double(beats[i+1]-beats[i]))/30
}
func cue(_ start:Double,_ dur:Double,_ gain:Double,_ kind:String,_ pitch:Double=1,_ pan:Double=0){
 var phase=0.0,low=0.0,deep=0.0
 let count=Int(dur*Double(rate))
 for j in 0..<count{
   let n=Int(start*Double(rate))+j
   if n<0 || n>=length {continue}
   let x=Double(j)/Double(count),t=x*dur
   let r=noise()
   var freq=200.0,env=1.0,air=0.0,tone=1.0
   let arch=sin(Double.pi*x)
   switch kind{
   case "air","spin":
     let swirl=kind=="spin" ? 0.63+0.36*sin(32*x-14*x*x):1.0
     low+=(r-low)*(0.025+0.17*(1-x)*swirl)
     deep+=(low-deep)*0.018
     air=(low-deep)*1.8+deep*2
     env=arch*arch*swirl
     tone=0
   case "pull":
     freq=240+590*x*x+22*sin(42*x)
     env=arch*0.58
     air=r*0.055
   case "spring":
     freq=195+420*exp(-7*x)+135*cos(16*x)*exp(-2.8*x)
     env=exp(-4*x)*min(1,t*150)
   case "bubble":
     freq=340+530*(1-exp(-6*x))
     env=exp(-5*x)*min(1,t*260)
   default:
     freq=115+310*exp(-43*x)
     low+=(r-low)*0.47
     air=low*exp(-18*x)*1.3
     env=exp(-6*x)*min(1,t*1200)
   }
   phase+=2*Double.pi*freq*pitch/Double(rate)
   let wave=sin(phase)+0.19*sin(2*phase)+0.06*sin(3*phase)
   let sample=gain*env*(tone*wave+air)*(1-x*x)
   let pos=pan*(kind=="air" ? 2*x-1:1)
   channels[0][n]+=sample*sqrt(1-pos)
   channels[1][n]+=sample*sqrt(1+pos)
 }
}
for (i,m) in [1.0,3.22,5,7.5,9.5,12,14.5].enumerated(){
 cue(at(m)-0.165,m==3.22 ? 0.63:0.38,0.29,"air",1,i%2==0 ? 0.45 : -0.45)
}
for (m,n) in [(0.0,3),(0.115,7),(2.2,3),(2.36,4),(5.0,4),(5.17,9),(7.5,2),(8,2),(8.5,8),(9.5,7),(9.75,9),(12,7),(12.22,7)]{
 let start=at(m)+0.045
 cue(start,0.16,0.26,"tap",0.9)
 for j in 1..<n{
   cue(start+Double(j)*0.032,0.066,0.09,"tap",2.5+noise()*0.5)
 }
}
cue(at(0.33),0.17,0.29,"tap",1.3)
cue(at(1.21),at(1.51)-at(1.21),0.19,"pull")
cue(at(1.91),0.58,0.28,"spring")
cue(at(3.84),0.16,0.2,"tap")
cue(at(5.89),0.2,0.23,"bubble",0.86,-0.43)
cue(at(6.56),0.2,0.23,"bubble",1.04,0.43)
cue(at(10.03),0.92,0.34,"spin")
for i in 0..<8{
 cue(at(12.6667+Double(i)*0.125),0.129,0.24,"tap",1.35+0.05*Double(i),Double(i)*0.13-0.45)
}
cue(at(15.24)-0.11,0.32,0.26,"air")
cue(at(15.24),0.25,0.4,"tap",0.67)
cue(at(15.59),0.36,0.2,"spring",0.7)
let soundURL=url.deletingPathExtension().appendingPathExtension("m4a")
func saveFX() throws {
 let audio=try AVAudioFile(forWriting:soundURL,settings:[AVFormatIDKey:kAudioFormatMPEG4AAC,AVSampleRateKey:rate,AVNumberOfChannelsKey:2,AVEncoderBitRateKey:192000])
 let buf=AVAudioPCMBuffer(pcmFormat:audio.processingFormat,frameCapacity:AVAudioFrameCount(length))!
 buf.frameLength=buf.frameCapacity
 for ch in 0..<2{
   for i in 0..<length {buf.floatChannelData![ch][i]=Float(0.87*tanh(1.9*channels[ch][i]))}
 }
 try audio.write(from:buf)
}
try saveFX()
let mix=AVMutableComposition()
let duration=CMTime(value:Int64(beats.last!),timescale:30)
for (file,type) in [(url,AVMediaType.video),(soundURL,AVMediaType.audio)]{
 let asset=AVURLAsset(url:file)
 let source=asset.tracks(withMediaType:type)[0]
 let track=mix.addMutableTrack(withMediaType:type,preferredTrackID:kCMPersistentTrackID_Invalid)!
 try withExtendedLifetime(asset){try track.insertTimeRange(source.timeRange,of:source,at:.zero)}
}
let export=AVAssetExportSession(asset:mix,presetName:AVAssetExportPresetPassthrough)!
export.outputFileType = .mp4
export.outputURL=output.appendingPathComponent("render.mp4")
export.exportAsynchronously{sem.signal()}
sem.wait()
print(export.status.rawValue,String(describing:export.error))

guard export.status == .completed else { exit(1) }
