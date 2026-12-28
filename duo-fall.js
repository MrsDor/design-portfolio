(() => {
  const box = document.querySelector('.duo')
  const art = box.querySelector('img')
  const motion = matchMedia('(prefers-reduced-motion: reduce)')
  if (motion.matches || !art.animate) return

  const fall = art.animate([
    { offset: 0, transform: 'translate(-3%, -62%) rotate(-5deg)', opacity: 0 },
    { offset: .16, transform: 'translate(0%, -53%) rotate(-1deg)', opacity: 1 },
    { offset: .35, transform: 'translate(3%, -40%) rotate(3deg)' },
    { offset: .61, transform: 'translate(-1.6%, -21%) rotate(-2.2deg)' },
    { offset: .82, transform: 'translate(.4%, 1%) rotate(.7deg)' },
    { offset: .91, transform: 'translate(-.2%, -1%) rotate(-.35deg)' },
    { offset: 1, transform: 'translate(0%, 0%) rotate(0deg)' }
  ], { duration: 1000, easing: 'linear', fill: 'both' })
  fall.pause()
  let frame = 0
  function update() {
    frame = 0
    const { top, height } = box.getBoundingClientRect()
    const start = innerHeight * .90
    const end = (innerHeight - height) / 2
    const progress = Math.max(0, Math.min(1, (start - top) / (start - end)))
    fall.currentTime = motion.matches ? 1000 : progress * 1000
  }
  function schedule() {
    if (!frame) frame = requestAnimationFrame(update)
  }
  update()
  window.addEventListener('scroll', schedule, { passive: true })
  window.addEventListener('resize', schedule)
  window.addEventListener('pageshow', schedule)
  motion.addEventListener('change', schedule)
  document.fonts.ready.then(schedule)
})()

;(() => {
  const row = document.querySelector('.tool-logos')
  const motion = matchMedia('(prefers-reduced-motion: reduce)')
  // The inner stickers lead so the outer ones never pass them.
  const timings = [[-1,.12,1],[-1,0,.76],[1,.04,.84],[1,.16,.96]]
  let frame = 0
  function update() {
    frame = 0
    const {top,height,width} = row.getBoundingClientRect()
    const progress = (innerHeight*.96-top)/(innerHeight*.46+height/2)
    const travel = (document.documentElement.clientWidth+width)/2
    timings.forEach(([side,start,end],i) => {
      const t = Math.max(0,Math.min(1,(progress-start)/(end-start)))
      const x = side*travel*(1-t)**2
      const wave = Math.sin(t*Math.PI*3)*(1-t)
      const tilt = side*(12*(1-t)**2-7*wave)
      row.children[i].style.transform = motion.matches || t===1 ? '' :
        `translate(${x}px,${wave*6}%) rotate(${tilt}deg)`
    })
  }
  function schedule() {
    if (!frame) frame = requestAnimationFrame(update)
  }
  update()
  window.addEventListener('scroll',schedule,{passive:true})
  window.addEventListener('resize',schedule)
  window.addEventListener('pageshow',schedule)
  motion.addEventListener('change',schedule)
  document.fonts.ready.then(schedule)
})()
