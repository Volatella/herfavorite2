# HER FAVORITE: the game script.
# Format reference: story/README_FORMAT.md
# Intimate scenes are implied with fades; violence is staged with light,
# sound and cuts rather than shown.

# =====================================================================
@chapter Chapter One | The Storm
# =====================================================================
@amb wind 0.9 3
@amb drone 0.2 4
@fx snow 1.6
@tint #c8ccd8
@walk player=tobin_soldier with=holt@34,vola_coat@78 layers=storm_far:0.25,storm_near:1 length=900 ground=150 speed=30 fade=1 hint="hold D or -> to follow her"
@at 10
> The wind came off the ridge in long, howling sheets, and the snow came with it.
@at 120
> She walked into it without slowing. Black hair whipped loose from her hood. Raven black against all that white: the only thing out here with any color left in it.
@at 250
> She moved the way smoke moves. A slow, rolling sway of the hips that no amount of coat could hide, as though the storm were weather that happened to other people.
@at 380
> Tobin had been watching it for nine hours. He could not seem to stop.
@at 470
Holt: She's not going to stop.
@at 540
Tobin: I know.
@at 600
Holt: Then come on. And watch your feet instead of her arse, or you'll go headfirst into a drift and I'll leave you there.
@at 700
> Five months ago a captain had asked for volunteers for the Cloven detail, and looked at the ground the whole time he asked. Two men stepped forward. Tobin stepped forward faster.
@at 820
> The light was going. The snow coming out of the sky looked less white than blue.
@endwalk
@tint #9aa4c0 2
@amb wind 0.5 2
> Ahead of them, the woman stopped.
> The wind screamed across the open ground, and she stood perfectly still, head tilted a little to one side, as if listening for something underneath the storm.
@sfx hiss
@portrait Vola vola_hood
@cg cg_storm 1.2 pan=16
@amb vola 0.25 4
> Then she turned her head, just far enough that they could see one eye catching the last of the light.
> It was red. Not bloodshot. Red all the way through, the deep, steady red of a coal that has just been blown on.
> It slid past Holt, unhurried, to Tobin, and rested there. It traveled down the length of him and back up again, the way a woman looks over a horse she is thinking of buying.
Vola: Stay close to me now. Both of you.
Vola: It's about to get interesting.
@cg off 1.5
@amb vola 0 3
> She started walking again.
> After a moment, so did they.

# =====================================================================
@chapter Chapter Two | The Door
# =====================================================================
@portrait Vola vola
@amb wind 0.25 2
@amb drone 0.25 3
@bg cave
@vignette 0.9
@show holt holt_in 118 156
@show tobin tobin_coat 178 156 left
@show vola vola_coat 222 156 left
> The cave found them more than they found it.
> The quiet hit them first. After a day of the storm in their ears, the silence was so complete it felt like pressure. Somewhere far back in the rock, water dripped in a slow and patient rhythm.
Holt: Fire. Let's get a fire going.
> Tobin's first match broke. His second went out in his fingers. On the third, the kindling caught.
@sfx hiss
@fire pit 151 148 0.8
@amb fire 0.45 2
@fx motes 0.6
> The cave came out of the dark around them. Black stone, wet and gleaming, running back into the hill until the firelight gave up on it.
> The woman did not come to the fire. She stood at the edge of the light with her back against the wall, watching them. Watching the wood, the matches, and the rifles laid out so neatly within reach.
> There was a small, crooked smile at the corner of her mouth.
Holt: Something funny, my lady?
Vola: Your captain was very insistent that I bring an [i]escort[/i].
Vola: I told him that where we're going, you would be no use to me at all. He sent you anyway. There are rules, it seems. So.
Vola[smile]: Here you are.
Vola: Though I suppose some of you are at least pleasant to look at.
> The fire popped. Neither man laughed. Tobin stared hard into the flames, and the color climbed slowly up his throat, and she watched it climb, and enjoyed it.
Holt: Where are we going?
> She didn't answer that.
@wait 1.2
> Then she pushed herself away from the wall, and with one smooth motion unbuttoned the heavy coat and let it slide from her shoulders.
@sprite vola vola_dress
@sfx boom
> It hit the stone with a wet, heavy sound.
> Beneath it she wore almost nothing: a slip of thin dark silk. Madness, in this cold. But she had not dressed for the cold. She had dressed for what came next. Anything heavier would only have burned.
Vola: Tobin. You're staring.
@choice
* Look away.
  > He looked away by reflex.
  > Then, helplessly, he looked back.
* Keep looking.
  > He did not look away. He could not have told anyone why.
@end
Vola[smile]: I don't mind. I only wanted you to know that I know.
@face vola right
@wait 0.6
> Then her fingers began to curl.
@sprite vola vola_fire
@glow hands 226 140 #ff3a1a 40 a=0.6 flicker
@amb fire 0.8 2
@sfx burst
@tint #ffd0c0 1
> Light came into them. A dull smolder beneath the skin, and then, all at once, flame.
> It did not flicker the way their small fire flickered. It moved with purpose, coiling around her wrists and up her bare arms, caressing her, as though it were something alive that knew her body well and was glad to be let out.
> The light it threw was the wrong color. Too deep. Too red. The same red as her eyes.
@shake 1 0.6
> She took one step toward the back of the cave.
@bg cave_door keep fade=0.6
@fire door 263 150 2.0
@amb rumble 0.3 1
> The dark at the back of the cave lit up. There was a door there: old and broad and banded with black iron, a few dozen paces from where they had warmed their hands.
> Flame ran up its face as if her footstep had struck a match the size of a man.
@move vola 262 3.2
> She walked toward it without hurry. At the threshold she paused, just for a moment: a slim dark figure framed in fire.
> Then she walked through it, and she was gone.
@hide vola fade=0.4
@unglow hands
@wait 1.0
@flash #ff2a1a 0.6 a=0.35
@shake 2 1.2
@sfx boom
@amb rumble 0.6 0.3
> From somewhere beyond the door, deep in the hill, something screamed.
> It was not her. They were both certain of that. It was joined by another, and then by a sound like a furnace door thrown open.
@flash #ff6a2a 0.8 a=0.45
@shake 3 1.0
Holt: Wood should last till morning. If we're careful with it.
Tobin: Yeah. Yeah, it should.
Holt: Wind's dropping, I think.
> It wasn't. Neither of them mentioned it.
@face tobin right
> Holt sat with his back to the burning door and his rifle across his knees, measuring the distance back to the tree line.
> Tobin did not look at the storm. He watched the doorway. Every time the fire beyond it surged, his breath caught, and it was not only fear.
@choice
* Watch the door.
  > You're staring. I don't mind. He had never seen anything so frightening in his life, and he had never wanted anything so badly.
* Watch the storm.
  > He tried. His eyes found their own way back to the doorway.
@end
Holt: Don't.
Tobin: Don't what?
Holt: Whatever you're thinking. Don't.
@amb rumble 0 3
> Beyond the door, the screaming stopped.
> They waited for it to start again. It didn't.
@unfire door
@amb fire 0.35 4
@tint #ffffff 3
@wait 1.5
> The door burned down slowly. The smell came after: smoke, and hot iron, and something thick and sweet that neither man wanted to name.
> At a little past half an hour, something moved in the dark beyond the doorway.
@show vola vola_bloody 262 156 left fade=1.2
@move vola 228 2.5
> She was covered in blood. Splashed across her arms, spattered up her throat. The silk hung in tatters. None of the blood, as far as either of them could tell, was hers.
> And she was not hurrying. She walked out of that hole in the hill like a queen coming down the steps of her own palace. Flushed. Rested. Her red eyes bright and lazy.
@portrait Vola vola_bloody
Vola: Well. That's done.
> She plucked up her coat, slung it over her arm, and crooked two fingers at them. Not the way you call a man. The way you call a dog that has wandered too far from heel.
Vola: Come along, boys. Put that out. We're leaving. And do try to keep up.
Holt: Now? It's dark. The storm...
Vola: Is nothing to me, and you'll be warm enough if you stay close.
Vola: I'm filthy, and I'm tired, and I want a bath. A long one. A hot one.
Vola: Unless you would rather stay here for the night. With whatever is left back there.
@sfx hiss
@unfire pit
@fx motes 0
> Holt kicked snow over the fire so fast he nearly put his boot in it.

# =====================================================================
@chapter Chapter Three | The Inn
# =====================================================================
@portrait Vola vola
@amb wind 0.15 2
@fx snow_soft 1.0
@bg inn_ext
@tint #b8c0dc
> The storm broke a little before midnight. It did not ease off so much as give up.
> Below them, where the road came down out of the hills, a long low building with yellow lamplight in every window. An inn.
@show vola vola_bloody 92 172
@show tobin tobin_coat 70 172
> Walking beside her was like walking beside a banked stove. More than once Tobin caught himself drifting nearer, until his sleeve brushed hers. Each time she glanced at him sidelong, and smiled, and said nothing.
Vola: Go on ahead. See to it.
@move tobin 214 2.4
> They went. They did not run, quite.
@bg inn_common
@amb crowd 0.5 1
@amb fire 0.3 1
@fire hearth 47 146 1.3
@fx motes 0.5
@tint #ffffff
@show innkeeper innkeeper 262 162 left
@show holt holt_in 226 162
@show tobin tobin_coat 206 162
@show drover drover 120 162
@show bett bett 82 162
@show girl1 girl 56 162
> The common room was warm and loud and smelled of woodsmoke, wet wool, and beer.
Innkeeper: Lads, I wish I could. I'm full up to the rafters. Storm's had the road shut two days. I've men sleeping in the stable.
> Holt did not reach for his rifle. He leaned in across the bar and looked the innkeeper in the eye.
Holt: It isn't for us. We're escorting someone. She'll be here in a few minutes, and she'll want that room.
Innkeeper: I've told you, there's nothing...
Holt: Vola Cloven.
@amb crowd 0.15 0.5
> The innkeeper stopped.
Holt: You'll have heard the name. Everyone's heard it. The most powerful sorceress there's ever been, so they say. Some say her grandmother lay down with something that wasn't a man.
Holt: Those bandits who burned the Haldane farm and killed the boy who ran for help. They had a hole up in the hills. She found it today. She went in alone.
Holt: They're not going to be a problem anymore. Not for anyone. Not ever.
> The silence spread across the common room like spilled water.
Holt: So. You're welcome.
Innkeeper: The front room. The big one. It'll be ready. I'll heat the water myself.
Tobin: Hot. She wants it hot.
@amb wind 0.4 0.3
@fx snow_soft 0
@sfx hiss
@tint #c8d0e8 0.4
> The door opened, and the cold came in with her.
@show vola vola_bloody 300 162 left fade=0.8
> She stood on the threshold and let the room look at her. The blood had dried on her arms in dark brown streaks. Every man in the room was looking at her body, and every one of them was afraid to be caught doing it.
@amb wind 0.0 1
@tint #ffffff 1
> She stepped inside and let her coat fall from her arm. She did not look to see where it landed. Someone would pick it up. Someone always did.
@prompt Pick up her coat.
@move tobin 286 0.6
> Tobin was across the room before anyone else had moved, gathering it off the floor. It was still warm from her. It smelled of smoke and something dark and sweet underneath, like cloves on a fire.
> She passed close by him. Without breaking stride, she ran one fingertip along the line of his jaw, from his ear to his chin.
Vola[smile]: Good boy.
@move vola 190 2.4
> The innkeeper came out from behind the bar, wringing his apron.
Innkeeper: My lady. Welcome, you honor us. The room is ready, the best in the house...
> She walked past him the way one walks past a chair.
@move vola 170 0.8
> She went up without a word, slow, letting the whole room watch her climb. Her boots left faint rust-colored prints on every step.
> At the top she glanced down over the rail. Her red eyes moved across all those frozen faces, idly, the way a cat looks at a garden full of birds. They stopped on Tobin. They stayed there a moment longer than they needed to.
@face vola left
@hide vola fade=1.4
@sfx hiss
@amb water 0.15 1
@amb crowd 0.35 3
> A door shut. They heard the slosh of water. The room breathed out.
Drover: Is it true? What they say about her?
> Holt did not ask which part. There was too much of it to choose from.
> They said she was a thousand years old. That her name was in the oldest chronicles in the capital, in hands nobody could read anymore, and the woman in those pages had red eyes and set cities on fire.
> They said she could open doors in the air and call things through them, things with too many joints. They said she could not be killed. The old kings had tried. She had outlived every one of them.
> And so the kingdom had done the only thing it could with a fire it could not put out. It built a hearth around her. Titles. Rooms. An escort, wherever she went.
> In the barracks they spoke of the post the way men speak of a fever ward. Only two kinds of men ever answered the call: the desperate, and the infatuated.
> Holt knew which kind he was. He had a figure in a moneylender's ledger he would never pay off on a soldier's wage.
> He looked across at Tobin, standing in the middle of the floor holding her coat as if it were something precious, touching his own jaw with two fingers.
> He knew which kind that one was, too.
Drover: Is it true?
Holt: Every word.
@amb crowd 0.4 2
@explore actor=tobin min=24 max=300 count=inn_looked hint="A D to move     E to look"
@spot bett 80 "The girl by the fire"
> A girl by the hearth, round-faced and freckled, flour still on her sleeves. She was looking at the coat in his arms the way you look at a snake on a warm stone.
Bett: Is that hers?
Tobin: It is.
Bett: Does she let you touch her things? Just like that?
Tobin: Somebody has to pick them up.
> She laughed, and then looked guilty for laughing, and then laughed again.
Bett: I'm Bett. You can come and tell me about her. After. If she lets you.
@set bett
@spot stairs 186 "The stairs"
> Rust-colored prints on every step, going up. Fainter toward the top, as if she had been wearing the blood off as she climbed.
~ Nobody went up. Nobody even looked up, now. They were all very carefully looking at their beer.
@spot holt 222 "Holt"
Holt: You can put that down, lad.
Tobin: Where?
> Holt looked around the room: the wet benches, the sticky bar, the dogs under the tables. There was nowhere good enough. He saw Tobin see it, too, and looked away.
Holt: Keep it, then.
@spot keeper 258 "The innkeeper"
> The innkeeper was filling kettles with shaking hands, two at a time, and setting them on the fire behind the bar.
Innkeeper: I said I'd heat it myself. I've the girl helping. Don't tell her.
Tobin: She won't care, as long as it's hot.
Innkeeper: That's what frightens me, son.
@spot bench 122 "Sit down with her coat" exit
> He found a bench by the wall, out of everyone's way, and sat with her coat across his knees.
@choice
* Fold it.
  > He folded it, the way they had been taught in barracks to fold a greatcoat. Sleeves in. Collar square. He laid it across his knees like a flag.
  @set coat_folded
* Hold it.
  > He did not fold it. He held it in his lap with both arms around it, like something that might get cold.
  @set coat_held
@end
> It was still warm when the second round came. It was still warm an hour later.
@endexplore

# =====================================================================
@chapter Chapter Four | The Bath
# =====================================================================
@bg inn_common
@amb crowd 0.6 1
@amb fire 0.3 1
@amb water 0.05 1
@fire hearth 47 146 1.3
@fx motes 0.5
@show holt holt_in 134 162
@show drover drover 158 162 left
@show bett bett 64 162
@show tobin tobin_shirt 82 162 left
@show girl1 girl 104 162 left
> It took the better part of an hour for the room to forget her.
> When Vola Cloven bathed, she took her time about it, and she did not care to be disturbed. Every escort learned that in his first week. They had heard the story of the man who knocked. Nobody had ever told them the ending.
> So for a while, at least, they were off the leash.
> Holt laughed out loud at a hand of cards for the first time in two days. Tobin found his way to the hearth, where the local girls were.
> All day he had been looked at the way she looked at him: like a toy, like a private joke. He wanted badly to be looked at like a man.
Bett: Is she really a thousand years old? Did you see her do magic? Is it true about the bandits?
> He told them, more or less. He made it sound braver than it was.
> By his fourth cup she had pulled him by the front of his coat into the shadowed corner by the woodpile, laughing against his mouth, telling him her mother would skin her alive if she knew.
@move tobin 40 1.4
@move bett 30 1.4
@fade out 1.2
@bg inn_bath fade=0
@amb crowd 0.12 0.1
@amb water 0.35 0.1
@amb fire 0 0.1
@fx motes 0
@fx steam 1.0
@show vtub vola_tub 135 129
@glow candle1 72 96 #ffb04a 22 a=0.4 flicker
@glow candle2 250 96 #ffb04a 22 a=0.4 flicker
@fade in 1.5
~ Upstairs, in the copper tub, Vola Cloven was listening.
~ The floorboards of this miserable inn were thin as paper, and her hearing was not a human woman's hearing. She could pick his voice out of that braying room the way she could pick one coal out of a fire.
~ Telling stories. Making himself sound brave. Laughing.
~ He had not laughed once all day with her.
@fx steam 2.0
~ Then the giggling changed. She knew that kind of giggle. She had been hearing it in taverns for a thousand years.
~ A bench scraped. And then, quite clearly, the small wet sound of a kiss.
@fx steam 4.0
@amb water 0.8 2
@tint #ffc8b8 2
@shake 0.6 2.0
~ The bathwater began to boil.
~ Nine hours he walked behind me with his eyes on me like a starving dog at a butcher's window, and I let him. I was saving him. And the first time I turn my back, some round-faced rosewater nothing gets her paws on him.
~ She could set the floor on fire. A neat little circle of it, right under that corner by the woodpile.
~ But he would be frightened of her, and he would hate her a little, and she did not want that. Not yet. She wanted him to come to her. Red to the ears and stammering, and hers.
~ [shake rate=10 level=4]Later,[/shake] she promised the girl, through the floor. You and I will talk later.
@fx steam 1.4
@amb water 0.35 2
@tint #ffffff 2
> She sat up. She drew a long breath and put every ounce of honey she owned into her voice.
@bg inn_common fade=0.3
@fire hearth 47 146 1.3
@amb crowd 0.6 0.2
@show holt holt_in 130 162
@show drover drover 150 162 left
@show bett bett 36 162
@show tobin tobin_shirt 46 162 left
@show girl1 girl 100 162 left
@vignette 0.9
@amb crowd 0 0.15
@sfx bell
Vola: [color=#ff7a6a]Soldier.[/color]
> The voice came down the stairwell the way the smell of smoke carries: low and warm and impossible to ignore. Every sound in the room stopped dead.
Vola: The young one. Come here.
> Bett went still against him. Then she slid out from under his arm without a word, as if he had suddenly become hot to the touch.
@move bett 70 0.8
> Across the room Holt caught his eye, looked back at him without any expression at all, and then looked down at his cards.
@prompt Go up the stairs.
@move tobin 170 2.4
@fade out 0.8
@bg inn_bath fade=0
@amb water 0.3 0.1
@amb crowd 0.06 0.1
@fx steam 1.6
@show vtub vola_tub 135 129
@show tobin tobin_blush 236 152 left
@glow candle1 72 96 #ffb04a 22 a=0.4 flicker
@glow candle2 250 96 #ffb04a 22 a=0.4 flicker
@portrait Tobin tobin_blush
@fade in 1.0
> The room was full of candlelight and white mist. In the great copper tub, far too hot for anyone else to bear, Vola Cloven lay back with her arms along the rim and her eyes half closed.
> All the blood was gone. Her black hair hung wet over the side and nearly touched the floor.
> He looked at the ceiling. Then at the wall. Then at his boots, which seemed safest.
@face tobin right
Tobin: My lady.
Vola[laugh]: Oh, look at you. Red to the ears. You've been busy downstairs, I think.
@if coat_held
Vola[smile]: And you held my coat in your lap all evening, like a little girl with a kitten. Oh, yes. I could feel that too.
@else
Vola: And you folded my coat. Sleeves in, collar square. Like a good little soldier.
@endif
Vola[smile]: You're cute. Has anyone told you that? I suppose the little one by the woodpile did.
Vola: Wine. Red. Whatever passes for the best in this place.
@fade out 0.5
@fade in 0.5
> When he came back, she had not moved. She took the cup, and her wet fingers slid over his, slowly, and stayed a moment longer than they needed to. Warm like the side of a kettle.
Vola: I didn't say you could leave.
@amb vola 0.2 3
Vola: Sit. Pour yourself one. I've been talking to bandits and soldiers and innkeepers all day, and none of them had anything worth hearing. You'll do better. Or you won't, and I'll be bored, and we'll see what happens then.
Vola: Now. Tell me your name.
Tobin: You know my name, my lady. You've known it for months.
Vola[smile]: Of course I know it. I want to hear you say it. Here. Like this.
Tobin: Tobin. Tobin Marsh.
Vola: [i]Tobin.[/i]
> She rolled it around in her mouth like the wine, and somehow it sounded like something else entirely.
Vola: All day long you followed me. Step for step. And I don't believe your eyes left my backside once in nine hours.
Vola: I could feel it. Like a hand. I rather liked it.
Vola: But now here you are, with nothing between you and what you were staring at all day but a little water and steam, and you can't lift your eyes off your own boots. Why is that, I wonder?
@wait 0.8
Vola[cold]: Look at me.
@still 3 ( keep your eyes down )
Vola[hungry]: Tobin. [i]Look at me.[/i]
@prompt Lift your eyes.
@face tobin left
@cg cg_bath 1.2
@amb vola 0.3 3
@vignette 1.0 0.4
@amb heart 0.4 0.5
> She had sat up a little in the water. Not much. Enough. Steam curled around her bare shoulders, and she was watching his face the way a cat watches a mouse decide which way to run.
> He could not breathe. He could not look away. He did not want to.
Vola[smile]: There. Was that so hard?
Vola[smile]: Don't answer that.
@cg off 1.2
@amb heart 0 2
@vignette 0.85 1
Vola: Very well. Let's make this interesting. What do you want?
Vola: Don't tell me duty. No one takes this post for duty. They take it because they want something, and I'm the only one who could give it to them.
Vola: Gold? I have more than your king. Power? I could set you over this whole valley before breakfast. Or...
Vola[smile]: Me. You wouldn't be the first. Go on. Say it.
> He thought about it honestly, which was a mistake. He knew it was a mistake even as he opened his mouth.
@choice
* ~Gold.
* ~Power.
* ~You.
* I just wanted to see you.
  @amb vola 0 2
  @amb tobin 0.3 2
  Tobin: I just wanted to see you, my lady. Up close. Not from the back of a column. Everyone talks about you, and nobody's ever really seen you.
  Tobin: And then I suppose I'd like to go home someday, after. And have someone there.
@end
> She looked at him for a long moment. Then she clicked her tongue: the sound a jeweler makes at a stone with a flaw in it.
Vola[pout]: Oh, Tobin. That's [i]dull[/i].
@amb tobin 0 1.5
Vola: I can't give you that. No one can. You'll want it your whole life and never get it, and you'll call it a tragedy, when really it was just bad shopping.
Vola: Gold, power, or me. Those I could have handed you tonight. Those would have been fun.
> She closed her eyes. After a long while she held her cup out to one side, into empty air.
Vola: Hold that. Don't drink it.
> He held it. Every so often she held out her hand without looking, and he put the cup into it, and she drank, and held it out again.
> It was quiet up here. It was warm. Downstairs, faint and thin, the fiddler had started up again.
Vola: Tobin. My hair. It still smells of smoke.
Vola: Wash it. Don't pull, and don't get any in my eyes, or I will be very cross with you.
Vola[smile]: Consider it a promotion.
@mash 10 Wash her hair. Gently.
@amb heart 0.3 1
@bpm 80
> Her hair was heavy and impossibly long, black as ink in his fingers. He worked the soap through it the way he had seen his mother do for his sisters.
> When his fingertips found her scalp she made a sound, soft and deep. It went through him like a struck bell.
Vola[smile]: Mm. Yes. There.
Vola: You have gentle hands. For a soldier.
> She caught his wrist and drew his hand down to the nape of her neck, where the skin was hot as a coal, and held it there. He could feel her pulse beneath his palm. Slow, and strong, and utterly unafraid.
> He thought, quite clearly, that he would die for her.
@fade out 2.0 #000000
@bpm 96
@amb heart 0.5 2
@wait 1.5
Vola: Don't stop.
@wait 1.5
> He didn't.
@wait 1.0
@amb heart 0 0.3
@sfx hiss
@fade in 0.3
Vola[cold]: That's enough. You may go.
> She tipped her head back against the rim and looked up at him, upside down, eyes glittering with laughter.
Vola[laugh]: Go on. Before you embarrass yourself.
@bg inn_common
@fire hearth 47 146 0.9
@amb water 0 1
@amb crowd 0.15 1
@tint #c0b0b8
@show holt holt_in 150 162
@show tobin tobin_shirt 200 162 left
@show bett bett 64 162
@show innkeeper innkeeper 262 162 left
> It was well past two when Tobin came down the stairs like a sleepwalker, sleeves soaked to the elbow, shirt half untucked.
> By the hearth, Bett went pale, and then, slowly, red to the roots of her hair. At the bar the innkeeper made a small, private sign against evil.
Holt: Well?
Tobin: I washed her hair.
Holt: Right. Course you did.
> Behind them, the whole room was still listening, and not one person in it believed him.

# =====================================================================
@chapter Chapter Five | The Hearth
# =====================================================================
@portrait Tobin tobin
@bg inn_common
@fire hearth 47 146 1.3
@amb fire 0.4 1
@amb crowd 0.3 1
@show holt holt_in 210 162
@show tobin tobin_shirt 194 162 left
@show bett bett 64 162
@show girl1 girl 84 162 left
@show girl2 girl 96 162 left
@show innkeeper innkeeper 262 162 left
> Nobody heard the door open the second time.
@amb crowd 0 1.5
@tint #ffd8c8 1.5
> The air near the stairs went dry. The lamp flames along the wall leaned, all at once, the way grass leans before a wind.
@show vola vola_gown 176 162 left fade=1.6
@amb drone 0.35 2
> She had dressed, after a fashion: a gown of deep red the innkeeper's wife must have kept for weddings. Her hair hung washed and gleaming, black as a hole in the world. She looked rested, and lovely, and perfectly calm.
> Her eyes went across the room once, and stopped on Bett.
Vola: You. The giggler.
Tobin[scared]: My lady...
@move vola 104 2.2
> She did not look at him. People got out of her way without seeming to decide to. Bett backed away and found the warm stones of the chimney behind her, and there was nowhere else to go.
Vola: He was mine all day. And you had your hands all over him in a corner, while I could hear. Did you think I couldn't hear?
Vola: Everyone always thinks that.
Bett: Please.
@amb heart 0.6 0.2
@bpm 120
@wait 1.0
> Vola smiled at her.
@sprite vola vola_gown_bloody
@sfx burst
@flash #ff0000 0.25 a=1
@shake 3 1.0
@fade out 0.05 #6a0008
@amb fire 1 0.1
@wait 0.6
@hide bett fade=0
@flash #ff0000 0.25 a=1
@wait 0.4
> What happened after that, nobody in the room was ever able to describe properly. In time most of them stopped trying.
> It was too fast, and too loud, and too red.
> One of Bett's friends threw herself at Vola's back, both hands on her shoulder. It was the bravest thing anyone did that night. The fire came up out of Vola's skin to meet her.
@sfx boom
@hide girl1 fade=0
@fade in 1.5
@amb fire 0.4 2
@amb heart 0.3 3
@tint #e8b8b0 1
> And then it was over.
> Nobody screamed anymore. It was past that.
> She stood in the middle of it, breathing a little quicker, fire licking lazily along her forearms, her eyes wide and wild. Savage, and gorgeous, and not human at all.
> Some sick, shameful part of Tobin wanted her more in that moment than he had ever wanted anything. He hated himself for it. It did not stop.
@portrait Vola vola_pout
> She ran a hand back through her hair. Her fingers came away dark. Fat red drops fell from the ends and pattered on the floorboards.
Vola: Oh, for pity's sake. I only just washed it.
@face vola right
@portrait Vola vola_bloody
Vola: Tobin. Be a dear. Fetch more hot water.
@amb crowd 0.9 0.1
@sfx burst
@shake 2 1.2
@hide girl2 fade=0.3
@hide drover fade=0.3
> The room broke. Everyone screaming at once, a crush of bodies and overturned benches toward the doors, and the cold coming in across the floor in long white breaths.
@amb crowd 0 3
@hide vola fade=1.0
> The innkeeper stayed behind his bar. It was his inn. He had nowhere else to go.
> And the soldiers stayed.
> This was not the first time. A ferryman at Coldwater. A merchant's guard on the east road.
> Tobin had walked into the trees afterward and been sick behind a pine, and Holt had stood there saying nothing until he was finished. You did not get used to it. You only learned what to do with your face.
> But those had been strangers. Two hours ago a girl had told him her mother would skin her alive, and kissed him anyway. He had not even known her surname.
@if bett
~ [i]Does she let you touch her things? Just like that?[/i]
~ Bett. Her name had been Bett. She had told him by the fire, and laughed, and looked guilty for laughing.
@endif
> It was his fault. Not the doing of it. But the reason.
Holt[worried]: Go and get the water.
Tobin: She...
Holt[worried]: I know, lad. I was here. Go and get the water. Before she has to ask twice.
@fade out 1.0
@bg inn_bath fade=0
@amb heart 0 1
@amb water 0.3 0.1
@amb fire 0 0.1
@fx steam 1.2
@tint #ffd0d0
@show vtub vola_tub 135 129
@show tobin tobin_shirt 200 152 left
@glow candle1 72 96 #ffb04a 22 a=0.4 flicker
@glow candle2 250 96 #ffb04a 22 a=0.4 flicker
@fade in 1.0
> The door was open. She was back in the tub, wringing out her hair, and the water that ran from it was red. She was humming.
@portrait Vola vola_smile
Vola: There you are. Pour it in. Slowly, now. Over my hair.
> He kept his eyes on the stream of water and nothing else. He watched the red wash out of the black until her hair gleamed clean again.
Vola: Lovely. You're a treasure. You may go.
@move tobin 236 1.0
> He put his hand on the door frame, and stopped. Perhaps it was not courage. Perhaps the stone in his stomach had become too heavy to carry downstairs.
Tobin: My lady. Why?
@hide vtub fade=0.1
@show vola vola_robe_down 254 152
@amb heart 0.7 0.1
@bpm 110
@sfx hiss
@vignette 1.0 0.2
> He did not hear her rise. There was only a warmth at his back, sudden and close, like standing too near a forge.
> And then a hand closed around his throat from behind.
@face tobin right
> It did not squeeze. Not quite. The thumb rested just under the hinge of his jaw, where he could feel his own pulse hammering against it. She turned him around to face her with it, easily.
@portrait Vola vola_smile
Vola: Why? Oh, Tobin. Because I've decided I [i]adore[/i] you.
Vola: You're sweet, and you're foolish, and you have such gentle hands. Somewhere in there I decided that you're mine.
@whisper Mine.
Vola[cruel]: And I don't share what's mine. Not with anyone. Certainly not with some giggling little thing in a tavern corner.
Vola[smile]: There. Now you know. Doesn't that make you feel special?
> She laughed, low and pleased, and let go of his throat. She patted his cheek, twice, the way you pat a good dog.
Vola: Off you go. Close the door on your way out. And Tobin?
Vola[laugh]: Do try not to let anyone else touch you. I'd hate to have to bathe a third time tonight.
@fade out 1.5
@amb heart 0.2 2
> He stood on the landing in the dark with his hand on the latch for a long time, feeling the print of her fingers on his throat. Still warm. As if they had been burned there.

# =====================================================================
@chapter Chapter Six | Mine
# =====================================================================
@portrait Vola vola
@bg inn_common
@fire hearth 47 146 0.6
@amb fire 0.2 1
@tint #a8a0b0
@show holt holt_in 150 162
@show tobin tobin_shirt 172 162 left
@show innkeeper innkeeper 70 162
> The common room was empty now except for the two of them and the innkeeper, on his knees by the hearth with a bucket and a brush. Someone had thrown a tablecloth over what was left.
Holt: What did she want?
Tobin: Water.
Holt: And?
Tobin: And nothing. She had her water. Then she sent me off.
> Holt looked at his throat. Tobin pulled his collar up.
Holt[worried]: Lad. Whatever she said to you up there, you'd do better to tell me. I've been on this detail longer than you.
Tobin: I don't want to talk about it.
Holt: I know you don't. That's why you should.
Tobin: I said no. I'm going to bed.
> The innkeeper gave him the second-best room in the house, the one next to hers, without being asked.
> A girl was dead downstairs under a tablecloth, and the man who owned this place had given them his best rooms. He had heated the water.
> Of course he had. What was he going to do? Ask her to leave?
@bg inn_room
@amb fire 0.15 1
@amb water 0.06 1
@amb room 0.2 2
@show tobin tobin_shirt 170 152
@glow grate 271 146 #ff6a2a 44 a=0.4 flicker
@glow pane 60 30 #8aa0d0 30 a=0.25
> Through the wall, faintly, he could hear water moving. He listened to it for longer than he should have.
@explore actor=tobin min=16 max=304 hint="A D to move     E to look"
@spot door 26 "The door"
> The latch was cold. Down the stairs, past the tablecloth, out into the snow. South. Eleven days, if the passes were open.
~ He could go. Nobody would stop him. That was the strange part. Nobody would even try.
> He took his hand off the latch.
@spot window 60 "The window"
@amb tobin 0.2 2
> Snow, and the stable roof, and the road going south into the dark. Somewhere down it, eleven days off, a farm with a lamp in the window.
~ Someone waiting at home. He had said that out loud tonight. To her.
@amb tobin 0 3
@spot grate 270 "The fire"
> Somebody had laid a fire for him without being asked. It burned low and quiet. Everyone in this house was being very careful with him now.
@spot wall 302 "The wall"
> He put his palm flat against the boards. They were warm. On the other side, a few feet away, water moved, and stopped, and moved.
~ He stood there longer than he meant to. He did not take his hand away.
@spot bed 172 "Lie down" exit
> He lay down on top of the blankets in his shirt, certain he would never sleep again.
@endexplore
@hide tobin fade=1
@fade out 2.5
> He was asleep in minutes.
@bg dream fade=0
@amb fire 0 0.1
@amb water 0 0.1
@amb drone 0.6 2
@amb heart 0.4 2
@amb vola 0.3 3
@amb room 0 1
@bpm 70
@fx embers 1.0
@vignette 1 0.1
@fade in 2.0 #000000
> The dreams were not his. His own dreams were muddled things. These were sharp, and bright, and terribly clear, and every one of them was her.
@whisper Mine.
> Vola, walking ahead of him through the snow, the snow melting into steam where her feet came down.
@whisper Mine.
> Vola at the threshold of the burning door, looking back at him. Just him. [i]I don't mind.[/i]
@whisper Mine.
> Vola in the bath, her throat long and pale and wet. [i]Don't stop.[/i]
@whisper Mine.
@show dv vola_robe_down 160 140 fade=2.5
@glow dvg 160 120 #ff3a1a 70 a=0.35 flicker
> Vola at the foot of an enormous bed in a room of red stone, fire burning in every corner, holding out her hand to him. He could feel the heat of it from across the room.
@whisper Mine.
@whisper Mine.
> They pressed on him, insistent, as if someone were leaning their whole weight against a door in his head.
@whisper Mine.
@whisper Mine.
@whisper Mine.
@title [shake rate=14 level=10]Mine.[/shake]
@sfx boom
@fx embers 0
@flash #ffffff 0.4 a=0.6
@bg inn_room fade=0
@amb drone 0.15 0.5
@amb heart 0.7 0.1
@bpm 130
@show tobin tobin_shirt 170 152
@glow grate 271 146 #ff4a1a 30 a=0.25 flicker
@tint #8890a8
> He woke with a jolt, gasping, his shirt soaked through with sweat.
> The fire had burned down to a dull red glow. The room was dark.
> And there was someone standing in the corner.
@glow shadow 26 84 #ff1a1a 3 a=0.8
@wait 1.2
@choice
* Look closer.
  > He narrowed his eyes. A tall, narrow patch of dark beside the wardrobe: the curve of a hip, the line of a shoulder, the fall of long hair.
* Close your eyes.
  > He squeezed his eyes shut and counted to ten.
@end
@unglow shadow fade=0.1
> He blinked, and it was only the corner of the room. Nothing else at all.
@bpm 90
> He let out his breath. A dream left over, that was all. He lay back and closed his eyes.
@wait 1.0
@sfx hiss
@shake 1 0.3
@show vola vola_robe_down 184 152 left fade=0
@glow eyes 180 124 #ff2a2a 8 a=0.8
@amb heart 0.9 0.1
@bpm 140
> A hand came down hard over his mouth.
> She was leaning over him in the dark, so close her hair fell around both their faces like a curtain, her red eyes glowing like the coals in the grate.
Vola: Shh. You'll wake the whole house.
> She kept her hand there until she felt him go still, which did not take long. Then she lifted the edge of the blanket and slipped into the bed beside him.
@hide vola fade=1.2
@unglow eyes
> She was warm. Not warm like a person. Warm like a hearthstone. She tucked her head under his chin and draped one arm across his chest, comfortably, possessively. He was no longer sure which of them was the pet.
@bpm 100
> Most of him was simply afraid. Most of him was thinking of Bett under the tablecloth, and understanding with slow, sinking clarity how completely he had ruined his own life.
> He would never go home. He would never have the someone waiting there.
~ I am in so much trouble.
Vola: Yes. You are.
@amb heart 0.6 0.5
> He went cold all over.
Vola[laugh]: Oh, Tobin. You think so loudly. Did you think I couldn't hear that too? The fear, and the guilt, and the wanting.
Vola[smile]: Especially the wanting. You're not exactly subtle about it.
Vola: I've known you since the barracks yard. I watched you step forward. I picked you out of that line before you'd even opened your mouth.
> She stretched up and pressed her lips to his throat, exactly where her fingers had been. Hotter than any kiss. Her teeth grazed him, barely.
Vola[smile]: Not tonight. I like you like this. Wanting. Lying awake. It suits you.
Vola: Now go to sleep. We have a long road tomorrow.
@amb heart 0 4
@fade out 4.0

# =====================================================================
@chapter Chapter Seven | The Mark
# =====================================================================
@portrait Tobin tobin_scared
@bg chest fade=0
@amb fire 0.5 1
@amb drone 0.3 2
@tint #ffffff
@marks show 0.35
@marks glow 0 0.1
@fade in 2.0
> He woke to gray light and the smell of something burning. Bitter, like hot metal and singed herbs.
> He tried to roll over, and could not. His wrists were tied to the bedposts with strips of the red wedding gown. His shirt was gone. And someone was sitting on his chest.
Vola[smile]: Good morning.
> She held a small clay bowl of something black and glistening that steamed in the cold air, and a needle, long and thin, the tip glowing a dull, sullen red.
Vola: You sleep like a stone. Do you know, I've been at this nearly an hour, and you've only just woken? It's very sweet. Hold still.
> He looked down at himself. Lines of black ink spiraled out from over his heart, branching across his skin. When he looked straight at them they were only lines. At the edge of his sight they crawled, rearranging themselves into letters in no alphabet he had ever seen.
Tobin: What are you doing?
Vola: Marking you. So everyone knows. So you know. So that if you ever wander off, I'll always be able to find you again.
Vola[hungry]: Now. Hold still. This next part is delicate.
@amb heart 0.6 0.3
@bpm 120
@marks draw 0.6 6
@resist Don't make a sound.
@shake 1.5 0.6
@flash #ff3a1a 0.3 a=0.4
> It felt like a line of fire being drawn slowly into him, through skin and muscle and down toward the bone. A thin, high whimper got out through his clenched teeth, and then another.
Vola[pout]: Tobin, really. You're making the most dreadful noise. It's putting me off my lines.
Vola: I can't work like this. You'll make me smudge something, and then where will we be?
Vola: Oh, never mind. We'll finish it at the manor. I have the proper tools there, and the proper room, and nobody will hear you whine.
Vola[smile]: It's only half done, anyway. It'll hold till then.
Tobin[fear]: Wait. My lady, please, you can't leave me...
Vola[smile]: I'll send someone. Don't go anywhere.
@amb heart 0.3 2
@marks hide
@bg inn_room
@show tobin tobin_marked 170 152
@glow grate 271 146 #ff6a2a 44 a=0.4 flicker
@tint #a8a8b8
> He heard her bare feet going down the hall. She was humming.
@show holt holt_in 40 152 fade=0.5
> It was Holt who came. He stopped dead on the threshold and looked at the knots on the bedposts, at the bowl on the windowsill, at the black lines across Tobin's raw red chest.
> Then he shut the door behind him and pulled out his knife.
@move holt 145 1.6
Holt[grim]: Hold still.
@portrait Tobin tobin_cry
> Tobin laughed, a short, cracked, awful sound, and then he was crying, and he could not stop that either.
> Holt cut him loose, carefully, and sat on the edge of the bed and waited. After a while he handed over his flask.
@portrait Holt holt
@amb holt 0.2 3
Holt[soft]: Aldous.
Holt: My given name. Five months on this detail together, and you've never called me anything but Holt or sir. Seemed like the time.
Tobin: Aldous. What is this? What did she do to me?
Holt[worried]: You know what it is. You knew last night. She's picked you, lad. You're her favorite now.
Tobin: What does that mean? What happens to me?
Holt: Depends which story. She's had favorites before. One every few lifetimes, maybe. And it goes one of two ways.
Holt: Some of them, she makes great. Generals. Warlords. Men who crossed whole countries and burned every army that came at them and were never beaten once.
Holt[worried]: And some of them she just keeps. Like a doll on a shelf. She plays with them, for as long as she likes. And then one day nobody sees them anymore.
Tobin: Which is it? How do you know which?
Holt: You don't. Sometimes it's the first one for a long while, and then it's the second.
Holt: You know how this kingdom started? King Aldric. The Conqueror. And who do you think stood behind him?
@tint #c0a8a8 2
@whisper The Red King
Holt: Forty years he won every battle he ever fought. They called him the Red King, on account of all the cities he burned, and nobody asked too hard where the fire came from.
Holt: At his crowning she sat down on the throne herself, before he could, and made him kneel at her feet to take his crown.
Holt: Then one day he rode off north with her, and never came back. His boy was nineteen. In thirty years on that throne he has never once said his father's name aloud.
@wait 0.8
Holt[worried]: That's your king, lad. The son of her last favorite.
@amb vola 0.12 3
> Tobin thought of the red stone room in his dream, and her hand held out to him across it. He wondered who else had been shown that room. Whether any of them had ever left it.
@amb water 0.1 2
@amb holt 0 3
@tint #ffffff 2
> Down the hall, faint and sweet, Vola Cloven was singing in her bath.

# =====================================================================
@chapter Chapter Eight | The Carriage
# =====================================================================
@portrait Tobin tobin_marked
@bg inn_ext
@amb wind 0.2 1
@fx snow_soft 0.8
@tint #c0c4d4
@show tobin tobin_coat 150 172
@show holt holt 126 172
> The carriage came for her at noon. Nobody had sent for it.
@amb rumble 0.3 1
@show carriage carriage -80 176
@move carriage 220 4.0 glide
@amb rumble 0 2
> It was black. Black lacquer so deep the snow seemed to vanish into it. Its wheels were rimmed in red gold, and its doors painted with coiling flames that seemed, if you looked too long, to move.
> Six horses drew it, black as the carriage, their eyes a dull ember red. The driver sat high on the box with his hat pulled low. Nobody could see his face.
Holt: Here we go. Back to the usual.
> Tobin's heart was beating hard. He was her favorite now. Not tonight, she had said. Which meant, surely, some other night.
> All summer he had trudged in the mud beside those wheels and wondered what it was like in there. Now, he thought, he would find out.
@show vola vola_velvet 196 172 left fade=1.0
> She came out in black velvet and furs, hair pinned up, like a queen on her way to her own coronation.
@prompt Open the carriage door for her.
@move tobin 188 0.8
> Inside was red velvet and soft lamplight and a warmth that rolled out over him like summer.
> She did not look at him. She stepped up past him, close enough that her furs brushed his arm.
@hide vola fade=0.2
@sfx boom
@amb drone 0.3 1
> Then she took the handle from his hand and drew the door shut in his face.
> Through the little window he could see her arranging her skirts. She had already picked up a book. As if he were a footman. As if he were furniture.
Holt: Come on, lad. Your place is out here. Same as always.
@fade out 1.2
@walk player=tobin_coat with=carriage@-14@4,holt@-40,soldier@-62 layers=road_far:0.2,road_near:1 length=820 ground=152 speed=24 fade=1 hint="hold D or -> to walk beside the carriage"
@at 0
@amb wind 0.7 2
@fx snow 0.9
@tint #a8b0c4 0.1
@at 20
> It was a long, gray, bitter day.
@at 130
> A foot from his shoulder, the whole way, there was the carriage. He could feel the heat of it through the lacquered wall.
@at 260
> She had kicked her shoes off. She was reading. Once she stretched, slow and catlike. Once she slept, her lips slightly parted.
@at 380
> She did not look at him. Not once.
@at 470
> The wanting grew until it was the only warm thing in him. And under it, sharper, a tightness beneath the marks, as if a hand had closed around his heart.
@at 600
Holt: Stop looking. She can feel it, you know. She always can.
@at 690
Tobin: Then she knows.
@at 760
Holt[worried]: Aye. I expect she does.
@endwalk
@bg carriage_in
@amb wind 0.15 1
@amb rumble 0.1 1
@fx none
@tint #ffffff
@show vola vola_sit 240 150 left
@glow lamp1 100 36 #ffb04a 34 a=0.4 flicker
@glow lamp2 220 36 #ffb04a 34 a=0.4 flicker
@portrait Vola vola_velvet
~ Inside the carriage, Vola Cloven had read the same page of her book eleven times.
~ It was a good book. She had written part of it herself, under another name, four hundred years ago. She could not have told anyone a single word on that page.
~ She had enchanted the window glass years ago. She could see out perfectly. Anyone outside saw only what she chose. What she chose for him to see was a woman who had forgotten he existed.
~ It was killing her. It was wonderful.
~ She had shut the door in his face on purpose. It had been the hardest thing she had done in a century. And his face. His [i]face[/i], when the latch clicked.
~ Come on. Come on, come on. Open the door. Take what you want. I can hear you wanting it from here. Be brave once in your sweet, stupid life.
~ If he had not opened that door by tomorrow night, she would rip it off its hinges herself and drag him in by the hair.
@amb rumble 0.3 1
~ High in the rocks above the road, faintly, something moved. Bandits. More of them. How tiresome.
~ Then she smiled, slowly. A fight might be exactly the thing.
@bg pass
@tint #ffb8a0
@amb wind 0.4 1
@show carriage carriage 150 166
@show holt holt 196 168
@show tobin tobin_coat 222 168
@show soldier soldier 110 168
> The bandits came out of the rocks at dusk. A dozen. More. Brothers and cousins of the men in the cave. They had known whose work it was, and they had come for her.
@sfx boom
@shake 3 0.6
@flash #ffd08a 0.2 a=0.6
> The first shot took a lead horse in the neck. The second took one of the new soldiers in the shoulder.
Holt: Down! Get down, behind the wheels!
@sfx boom
@shake 2 0.4
@show vola vola_velvet 172 168 fade=0.3
> The carriage door banged open. Vola Cloven stepped down into the snow in her black velvet and her stockinged feet, looking, more than anything, annoyed.
Vola[pout]: Really. I was at a good part.
@sprite vola vola_fire
@sfx burst
@flash #ff4a1a 0.6 a=0.7
@shake 4 1.5
@amb fire 0.9 0.2
@fire pass1 140 120 2.0
@fire pass2 170 96 1.6
@fire pass3 190 128 1.8
@tint #ff9a80 0.3
> She raised her hands, and the dusk turned red.
> Fire went up the cleft like water poured uphill. She walked into them, almost graceful, as if it were a dance whose steps she had known for a thousand years.
> The soldiers stayed behind the wheels. Nobody ever did anything else. That was the whole joke of it.
> But one of the bandits had circled wide, around the back of the carriage, creeping toward her unguarded back. Tobin saw him. Nobody else did.
@amb heart 0.8 0.1
@bpm 150
@show bandit bandit 60 168
@move tobin 90 0.5
@sfx boom
@shake 3 0.4
> They met in the snow behind the carriage. It was quick and ugly and nothing like the songs. They went down together, the big man on top, the knife coming down toward Tobin's throat.
@mash 14 Push the knife back.
@flash #ff3a1a 0.5 a=0.8
@sfx burst
> The heat in his chest flared white hot and went down his arms like lightning down a rod. He shoved. The knife went back, and back, and it was somehow in his hand instead.
@flash #8a0010 0.8 a=1
@hide bandit fade=0
@shake 2 0.5
@amb heart 0.4 2
@bpm 90
@unfire
@amb fire 0.2 3
@tint #c8a8b0 3
> Then it was over, and he was kneeling in the red snow, breathing hard.
@sprite vola vola_gown_bloody
> Vola was standing a few paces away, blood to the elbows, velvet scorched and smoking. Looking at him. At the knife in his hand, and the man beneath him, and the blood on his face.
> And then the corner of her mouth curved. Barely anything. But it went through him like the fire had gone through his hands.
@hide vola fade=0.3
@sfx boom
> Then she turned away, climbed back into the carriage, and pulled the door shut behind her.
@fade out 1.5
@bg road_far road_near
@show carriage carriage 140 156
@show tobin tobin_coat 140 152
@show holt holt 90 152
@fx snow 0.7
@amb wind 0.5 1
@tint #8890b0
@fade in 1.5
> Nobody said anything to him. The new men kept their distance. Holt looked at him once, hard and searching, and then did not look again.
> He was not cold at all. The heat had not gone away. He had killed a man, and it had been the most alive he had ever felt in his life, and she had seen it, and she had smiled.
> And now she had shut the door on him again. She was going to leave him out here all the way to the manor. As if he were furniture.
@amb heart 0.6 1
@bpm 110
@title [shake rate=8 level=6]No.[/shake]
@prompt Open the door.
@sfx hiss
@flash #ffb04a 0.6 a=0.5
@hide tobin fade=0.1
> It was hot under his palm. He turned it, pulled himself up onto the step of the moving carriage, and dragged the door shut behind him.
> He was inside.
> Without permission.

# =====================================================================
@chapter Chapter Nine | The Favorite
# =====================================================================
@bg carriage_in
@amb rumble 0.12 1
@amb heart 0.35 1
@bpm 96
@fx none
@show vola vola_sit 240 150 left
@show tobin tobin_sit 80 150
@glow lamp1 100 36 #ffb04a 34 a=0.4 flicker
@glow lamp2 220 36 #ffb04a 34 a=0.4 flicker
@vignette 0.95
@portrait Vola vola_bloody
> For a long moment neither of them moved. He waited for the fire.
> It did not come. Instead the corner of her mouth curved upward, and kept curving, until it was a real smile. The smile of a woman who has been waiting a long time for something and has finally gotten it.
Vola: Well. Look at you.
Vola[cold]: Sit.
Vola[smile]: I wondered how long it would take you. I had a wager with myself. I said the second night. You've beaten it.
Vola: No knock, either. No [i]my lady, please, may I[/i]. You just took the door and came in.
Vola[smile]: Good.
> She stretched out one bare foot and set it lightly against his shin. Then, unhurried, the way she did everything, she began to slide it upward. She watched his face the whole time, missing nothing.
@amb heart 0.55 1
@bpm 112
@move tobin 120 1.2 glide
Vola[laugh]: Mm. Still shy. Even now, with that man's blood on your face. It's a sweet combination.
Tobin[longing]: My lady...
Vola: Vola. In here, it's Vola.
@choice
* ~Vola.
* My lady...
  > He could not have said it if his life depended on it. She laughed at him, low and warm.
@end
@glow lamp1 100 36 #ffb04a 24 a=0.28 flicker
@glow lamp2 220 36 #ffb04a 24 a=0.28 flicker
@vignette 1.0 2
Vola: Do you know how long it's been since a man pursued me?
Vola: Not a king who wanted a weapon. Not a fool who wanted a story. A man who looked at what I am, at what I do, and felt his blood go hot instead of cold.
Vola[pout]: Centuries. Every man in the world learned to be afraid of me, and they were right to, and it has been so very, very dull.
Vola: And then, once in a long while, there's one who doesn't learn. Who watches me open a man up with my hands and doesn't go and be sick behind a tree. Or does, but comes back.
Vola: I saw your face at the hearth. You were horrified. And you wanted me so badly you could barely stand.
> He could not deny it. She would know if he lied.
Vola: That is a man with a little fire in him too. A hunger to be the one standing in the middle of it when it's over, with everyone else on their knees. It only needs feeding.
Tobin: Like the stories. Like the Red King.
@amb vola 0.22 3
Vola[smile]: Aldric. He was a farmer's son when I found him. Pigs and turnips. And I made him into the most feared man who ever lived.
Vola: I could do it again. It's been thirty years, and I've been so terribly bored.
@wait 0.8
@whisper Some she just keeps.
> Some she makes great. Some she just keeps.
~ Which am I?
@move tobin 200 1.0 glide
Vola[hungry]: Come here. Let me show you something.
@hide tobin fade=0.3
@hide vola fade=0.3
@bg chest fade=0.6
@marks show 0.6
@marks glow 0.2 0.1
@amb heart 0.5 1
@amb drone 0.35 2
> She tore his shirt open down the front. The marks on his chest were glowing: a dull red, like embers under ash. They had spread since the morning.
> And they were drinking. The bandit's blood on his skin was sinking into the lines, as if the ink had been thirsty all day.
Vola[laugh]: Oh, look at that. Look how hungry it is.
@marks draw 0.8 5
@marks glow 0.8 5
@tint #ffd8c8 4
> It did not hurt. It felt warm, like strong drink on a cold night. And under the heat his body was changing: the chest filling out, the shoulders broadening, years of work happening in the space of a few breaths.
Vola[smile]: This is only the beginning. Half a mark and one dead bandit, and look at you already.
Vola: Imagine what you'll be when it's finished. When you've fed it properly.
> Somewhere underneath it all, small and far away, a voice that sounded like Holt's was asking what exactly he was becoming. And whether there would be anything left of Tobin Marsh when she was finished.
Vola[smile]: Shh. You're thinking again. So loudly.
Vola: Stop thinking. It doesn't suit you. Not in here.
@marks glow 1.0 2
@amb heart 0.8 2
@bpm 120
@fade out 3.0
@marks hide

# =====================================================================
@chapter Chapter Ten | The Manor
# =====================================================================
@portrait Holt holt
@walk player=holt with=carriage@20@4,soldier@-30 layers=road_far:0.2,road_near:1 length=560 ground=152 speed=22 fade=1 hint="hold D or -> to walk"
@at 0
@amb wind 0.6 2
@amb holt 0.22 4
@fx snow 0.6
@tint #6a7090 0.1
@at 20
> Tobin did not come out of the carriage that night. Holt kept waiting for it.
@at 120
> The lamps inside were turned down low, after a while. And the sounds began.
@at 200
@amb heart 0.15 2
> Her laughter, first. Low and lazy and pleased. Then a murmur. Then a sound from Tobin, sharp and startled, like a man who has put his hand on a hot stove. Then another sound that was not like that at all.
@at 330
Pell: Well. Somebody's getting a promotion.
@at 380
Pell: Sounds like he's enjoying getting ate.
@at 430
Holt: Pell. That lad killed a man for her tonight, while the rest of us lay in the snow with our hands over our heads. He's not dead, and he's not ours anymore. Keep your mouth shut about it.
@at 520
@amb heart 0 2
@amb holt 0 4
> The sounds went on, on and off, until nearly dawn.
@endwalk
@bg manor_ext
@amb wind 0.4 1
@amb drone 0.4 3
@fx snow_soft 1.0
@tint #b0a8b8
@glow manor 160 70 #ff6a2a 120 a=0.25 flicker
@show carriage carriage 120 172
@show holt holt 214 168 left
@show soldier soldier 236 168 left
> On the third morning, they saw the manor.
> It stood on a spur of black rock above a lake frozen white as bone, and it looked as though it had grown there rather than been built. Towers crowding up against each other, as if the house had kept adding to itself for centuries.
> There was no snow on it. The snow fell toward the house and simply ceased to be, a few feet above it, in a faint shimmer of heat. Every window was lit, red-gold, like the eyes of the horses.
@show tobin tobin_marked 176 168 fade=1.0
@portrait Tobin tobin_lord_cold
> Tobin stepped down first. For a moment Holt honestly did not recognize him.
> The boyish softness had gone out of his face. The shoulders were broader.
> Across his chest and up the side of his throat the black marks curled, glowing faintly red. He was standing in the snow in an open shirt, and he did not look cold at all.
> He looked at the escort the way you look at a fence post you are walking past.
Holt[worried]: Tobin.
> Something flickered, just for an instant, behind Tobin's eyes. Something young and lost and frightened, like a face at the bottom of a well.
@show vola vola_velvet 160 168 fade=0.8
> Then Vola Cloven stepped down out of the carriage behind him, and it was gone.
> She took hold of his chin and turned his face toward her the way you would turn a dog's head to look at its eyes.
> She licked her thumb and rubbed a smudge off his cheek. Straightened his collar. Patted his chest twice, over the glowing marks.
@portrait Vola vola_velvet
Vola: There. Presentable.
> She swept past him toward the house and did not look back.
@move vola 130 2.0
Vola: Come, Tobin.
Vola[smile]: Heel.
> Pell made a small sound. It might have been a laugh. He strangled it at birth.
@still 3 ( he does not move )
> His jaw set. His hands closed into fists. For an instant Holt thought he might turn around and walk back down the road into the snow, and keep walking.
> Then he followed her. Up the black stone steps, two at a time, until he was exactly an arm's length behind her left shoulder.
@move tobin 145 1.2
> At the top the great doors opened by themselves, and heat and red light poured out over the two of them like water.
> And Holt, standing in the snow, watched the boy lift one hand and set it, slowly and deliberately, on the curve of her backside beneath the furs. And squeeze.
@amb wind 0 0.2
@wait 1.0
> For one terrible heartbeat, nobody breathed.
@sfx bell
> Then she laughed. Bright and warm and genuinely delighted. She patted his cheek, twice, the way she always did. Good dog. She laced her fingers through his and drew him in through the doors after her.
> What stayed with Holt was Tobin's face, in the last instant before the doors hid it. He had been smiling. Pleased with himself, and hungry, and slightly cruel.
> It was her smile. He had caught it from her the way you catch a fever.
@hide vola fade=0.6
@hide tobin fade=0.6
@sfx boom
@amb wind 0.3 2
Pell: Well. I suppose that's that, then.

# =====================================================================
@chapter Chapter Eleven | The Hall
# =====================================================================
@bg manor_ext
@fx snow_soft 1.0
@amb wind 0.3 1
@amb drone 0.4 2
@tint #b0a8b8
@show holt holt 200 168 left
@show soldier soldier 222 168 left
@show steward iron_servant 160 136 fade=1.5
> The thing that came out to fetch them was not a man.
> It was shaped like one, more or less, in a long coat of dark red livery. But it was far too tall, and it moved wrong, with too many joints in its long arms. Its skin was like iron cooling after the forge. Its eyes were two coals.
Steward: The mistress bids her escort dine.
Steward: Food. Fire. Beds. Come in out of the snow. She does not like her guests to go hungry. It reflects poorly on the house.
> In five months the great doors had never opened for any of them. He did not know what had changed. He thought, with a cold little twist in his gut, that he probably did.
@bg manor_hall
@fx none
@fx motes 0.6
@amb wind 0 1
@amb fire 0.5 1
@tint #ffffff
@fire h1 10 146 1.5
@fire h2 310 146 1.5
@glow b1 89 112 #ff7a2a 30 a=0.35 flicker
@glow b2 229 112 #ff7a2a 30 a=0.35 flicker
@show holt holt_in 150 162
@show soldier soldier 120 162
> Inside, it was summer. Fires burned everywhere, and none of them gave off any smoke at all. The walls were hung with portraits.
> Warlords and generals and kings, in the dress of a dozen centuries. Holt's eyes went to them before he could stop himself.
@explore actor=holt min=20 max=300 count=hall_looked hint="A D to move     E to look"
@spot armor 66 "A man in old armor"
> A man in armor older than anything in the capital's museums, standing before a burning city. Painted with real love: every flame picked out in gold leaf.
> Where his face should have been, there was only a black hole, scorched clean through the canvas to the stone.
@spot rider 206 "A man on a rearing horse"
> A rider on a rearing black horse, under the banner of a kingdom Holt had never heard of. The horse's face was exquisite. The man's was a burn.
~ Someone had done it carefully. Not in a rage. The edges were as neat as a cut.
@spot young 254 "A young man in a soldier's coat"
> The last one was smaller, and newer. The paint had hardly cracked. A young man in a plain soldier's coat, not so different from the one Holt was wearing.
> No face.
> Beside it, on the wall, an empty hook. Waiting.
@spot fire 300 "The fire"
> It burned on bare stone, with nothing to feed it and no smoke at all. He held his hand out to it, and felt nothing, nothing, nothing, until he was almost touching it, and then far too much.
@spot king 114 "A king in a red cloak" exit
@glow pface 115 52 #ff2a1a 10 a=0.3
> A king in a red cloak, crowned, one hand resting on the hilt of a sword. A young king. A beautiful one, probably.
@if hall_looked>=1
> It was the same as the others. Every one of them had had his face burned out.
@else
> Every one of them had had his face burned out.
@endif
@endexplore
@show favorite favorite 196 162 left fade=1.2
Old man: Don't look at them. She doesn't like it when guests look at them.
> A real man, this time. Sixty at least, with a soldier's shoulders gone stooped and the emptiest eyes Holt had ever seen in a living face. Like a house where nobody has lived for a long time.
> And on his throat, above the stiff red collar: marks. Faded and gray and no longer glowing. But the same.
Old man: Dinner is served in the small hall. If you'll follow me, sir.
@unglow pface
> There were others. Once he had seen the first, he could not stop seeing them. Big men, scarred men, men with the hands of swordsmen, who looked as if they had once been terrible.
> Every one with the gray marks on his throat. Every one with the same empty eyes.
> Favorites. Her old favorites. The ones she had finished with. And now they waited at her table.
@bg small_hall
@fire sh 270 146 1.8
@amb crowd 0.25 2
@show holt holt_in 130 162
@show soldier soldier 90 162
@show favorite favorite 156 162 left
> God, the food. Roasted fowl, glazed and crackling. Venison red at the center. Bread still steaming, honey in a pot, apples baked with cinnamon.
> More food than any of them had seen in their lives, in a house at the top of the world where nothing grew.
> They ate like starving men, because they were. For a few minutes, warm and full and half drunk in the firelight, they almost forgot where they were.
> Holt ate too. But he kept his back to the wall, and he kept watching the old man, who refilled his cup whenever it fell below half.
Holt: Who were you?
> For a moment, deep in those empty eyes, something stirred. Something old and far away, trying to rise up through dark water.
> Then it sank again.
Old man: I serve the mistress, sir.
> It was not kindness. He did not think she knew what kindness was. It was closer to manners. The way a great lady makes sure her hounds are fed.
@amb crowd 0 2
@hide soldier fade=1
@tint #9a8890 2
@wait 1.0
@show steward iron_servant 200 162 left fade=1.0
> It was nearly midnight when the steward came for him. It was holding a small bowl of black stone, full nearly to the brim with something thick and black and glistening.
> Holt had seen one just like it, on a windowsill at an inn.
Steward: The mistress requires more ink. She asks that you bring it to her. Personally.
Holt: Why me?
Steward: She did not say. I expect that she thought it would be amusing.
@fade out 1.0
@walk player=holt_bowl layers=stairs_wide:1 length=780 ground=152 speed=22 fade=1 hint="hold D or -> to climb"
@at 0
@amb fire 0.15 1
@amb drone 0.5 2
@amb heart 0.2 3
@tint #ffffff 0.1
@at 30
> The stairs went up and up, around and around, inside the tallest tower.
@at 200
> More portraits. All of them faceless.
@at 370
> The bowl was warm in his hands, warmer than it should have been. The stuff inside it moved sometimes, slowly, on its own, when he was not looking straight at it.
@at 600
> There was a door at the top. It stood open. Red light spilled out of it onto the stairs.
@endwalk
@bg red_room
@amb fire 0.6 1
@amb heart 0.5 1
@bpm 100
@fx embers 0.5
@fire c1 10 112 1.2
@fire c2 306 112 1.2
@show chain chain 170 115
@show tobin tobin_hang 170 162
@show vola vola_robe 200 162 left
@show holt holt_bowl 280 162 left
@glow marksg 170 140 #ff3a1a 26 a=0.35 flicker
@portrait Vola vola
> He knew the room the moment he stepped through the door, the way you know a place from someone else's nightmare. The red stone. The fires in every corner. The great dark bed.
> And in the middle of the room, Tobin was hanging from the ceiling.
> Wrists locked in manacles high above his head, toes barely touching the floor. Black silk tied across his eyes, and another strip between his teeth. The marks on his body blazing like coals in a forge.
Vola: Ah. Holt. Thank you, darling. Put it there, would you?
@move holt 236 1.0
Vola: No, no. Stay. Sit. I've been talking to him for an hour, and he's a terrible conversationalist at the moment.
@flash #ff3a1a 0.3 a=0.3
@shake 1 0.4
> She dipped a needle into the fresh ink. It hissed. She drew it along a curving line over his lowest rib, and Tobin's whole body went rigid in the chains.
Vola: Much better with the gag. He whimpers so. It throws off my lines.
@face vola right
Vola: Did you eat? Was it good? I told them to do the venison.
Holt: It was good. Thank you. My lady.
Vola: And tell Pell that if he ever again speculates within my hearing about what I do with my favorites, I'll show him. In detail. He won't like it nearly as much as he thinks.
Vola[smile]: You disapprove. I can taste it on you, like smoke. Oh, it's all right. Somebody ought to.
Vola: You've been loyal, Aldous. You've never once run, never once lied to me, and you didn't laugh at him in the carriage. I notice those things.
Vola: Your debt. The moneylender on Ash Street. Kell. Four hundred and twelve crowns, with the interest.
@wait 0.8
> Holt went cold to his fingertips. He had never told anyone.
Vola: Consider it paid. Think of it as a thank-you. For being kind to him. He needed a little kindness, I think, before I had him. Something to make the rest of it sweeter.
@amb heart 0.9 0.2
@bpm 140
@face vola left
> She drew the needle across Tobin's heart.
@flash #ff6a2a 1.2 a=0.9
@shake 3 1.2
@sfx burst
@glow marksg 170 140 #ffb04a 50 a=0.7 flicker
> He screamed behind the gag. The marks flared so bright that Holt had to squint against them. For a long moment the boy hung there, lit up from the inside like a lantern.
@glow marksg 170 140 #ff3a1a 30 a=0.4 flicker
@amb heart 0.5 3
@bpm 100
Vola[soft]: There. Finished.
> She laid her palm flat over his heart. Tobin pressed forward into her touch, blindly, the way a dog leans into a hand.
Vola[smile]: Isn't he beautiful? He's going to be magnificent. Better than the last one. Better than all of them.
@face vola right
> Her gaze drifted to the portrait by the bed. A man in red armor wearing a crown, on a hill above a burning city, with a woman in black at his side. The man's face had been burned away.
Vola[cold]: Do you know what I can't forgive about his son? He's [i]boring[/i]. Thirty years on the throne his father carved out with fire and blood, and what has he done with it? Treaties. Tariffs. A new bridge at Callow Ford.
Vola: Aldric had burned eleven cities by the time he was thirty. His boy cuts ribbons.
Holt: The king...
@wait 1.0
Vola: Is not the king. A king's son only gets the crown when the king is dead, Aldous. And Aldric isn't.
@amb drip 0.25 1
Vola[smile]: He's downstairs. In the cellars, under the lake, where it's cold. I keep him cold. He hates it so.
Vola: So I thought we might tidy up. Bring Aldric up into the light. Take his head off in the great square, in front of his son and the whole court. Then the son, of course.
@whisper Mine.
Vola[cruel]: And then a new king. A proper one. Mine.
Vola[laugh]: And since we'll have an army, and an army needs something to do... Lirren.
@amb drip 0 1
@bg lirren fade=1.2 keep
@tint #ffffff 0.1
@amb fire 0 1
@amb heart 0 1
@fx embers 0
@fx motes 0.3
> Lirren. A small green kingdom on the far side of the southern mountains, all vineyards and orchards and white stone towns along a slow river. A council of old men instead of a king. They had not fought a war in three hundred years.
Vola: They've forgotten what war even looks like. They'll stand in the squares of those pretty little towns and stare up at the smoke and not even understand what they're seeing.
Vola[laugh]: Oh, Aldous. Can you imagine their faces? I haven't had a proper war in so long.
@bg red_room fade=0.8
@amb fire 0.6 1
@fire c1 10 112 1.2
@fire c2 306 112 1.2
@show chain chain 170 115
@show tobin tobin_hang 170 162
@show vola vola_robe 200 162 left
@show holt holt_in 236 162 left
@glow marksg 170 140 #ff3a1a 26 a=0.35 flicker
Holt[worried]: My lady. That's treason.
@sfx burst
@flash #ff6a2a 0.6 a=0.4
> Vola Cloven threw back her head and laughed until the fires in the corners leapt up with her.
Vola[laugh]: Oh, darling. I'm older than the kingdom. I [i]built[/i] it. You can't commit treason against something you made with your own two hands.
Vola: Go on. Go to bed. We have a great deal to do, you and I, and the boy.
Vola[smile]: But first, tomorrow, I'm going to see what he can do.

# =====================================================================
@chapter Chapter Twelve | The Kneeling
# =====================================================================
@bg courtyard
@amb wind 0.2 1
@amb drone 0.3 2
@fx snow_soft 0.6
@show tobin tobin_lord 160 162
@show s1 iron_servant 210 162 left
@show vola vola_velvet 40 150
@portrait Tobin tobin_lord
> She tested him the next morning, in the courtyard, in the snow.
@sfx boom
@shake 2 0.5
@flash #ffffff 0.2 a=0.3
> The first of the iron-skinned things knocked him flat and broke two of his ribs. Vola laughed and told him to get up. He got up.
@sfx boom
@shake 2 0.5
> By noon he was throwing them.
@sfx burst
@shake 3 0.8
@flash #ff3a1a 0.5 a=0.6
@hide s1 fade=0.3
> By dusk he had torn the arm off one at the shoulder, and stood over it while its smoking ichor ran into the marks, and threw back his head and laughed. Not quite a man's voice anymore.
@fade out 1.5
@bg manor_ext fade=0
@tint #7a7090
@glow tower 172 22 #ff3a1a 30 a=0.6 flicker
@fade in 1.5
> That night, the window at the top of the tallest tower burned red until dawn. And the next night. And the next.
> The weeks ran together. The lake froze so hard it boomed at night like distant cannon. Tobin grew until his uniform would not close across his chest, and the servants brought him new clothes, black and red, cut like a lord's.
> The marks crept past his jaw and down to the backs of his hands, and never stopped glowing anymore. When he walked the halls, the gray-throated old favorites stepped aside for him and lowered their eyes.
@if seen_young
> In the great hall, beside the young soldier with no face, the empty hook was not empty anymore. Holt did not go and look. He did not need to. This one still had its face.
@endif
@bg manor_bath
@tint #ffffff
@amb water 0.4 1
@amb vola 0.28 3
@amb wind 0 1
@fx none
@fx steam 1.6
@portrait Vola vola_smile
> One night, deep in the winter, she called him to the bath.
> A pool sunk into the red stone floor, fed by a spring that came up out of the rock already steaming, lit by nothing but coals in the walls. Her hair floated out around her on the dark water like spilled ink.
Vola: My hair. It smells of smoke.
> It always smelled of smoke. He knew that by now. He knelt behind her the way he had once knelt beside a copper tub with his heart in his mouth.
> His hands had not shaken in weeks.
@prompt Take your time getting there.
> He knew where to press now. He knew the sound she would make. So he took his time, because she had taught him the waiting was half of it.
Vola: Better than the first time.
Tobin: I've had practice.
Vola: Do you remember what I asked you, that first night? In the tub?
Tobin: You asked me what I wanted.
Vola[laugh]: And you said something so dull I nearly had you killed. Ask me how close it was.
Tobin: How close was it?
Vola: Closer than you'd like. So. I'll ask again.
Vola[soft]: What do you want, Tobin Marsh?
@if seen_window
~ Eleven days south, he had thought once, at an inn window. He could not remember, now, what had been at the end of them.
@endif
@choice
* ~I'd like to go home someday.
* You.
  Tobin: You. All of it. Everything you are.
  Tobin: And I don't want to have to ask for it.
@end
@amb heart 0.4 0.4
> Something moved in her face. He had never seen it before. For one instant the most dangerous woman in the world looked at him as if he had surprised her.
@sfx hiss
> Then she laughed, low and delighted, and pulled him down into the water with her, clothes and all.
@tint #ffb8a8 1
@fx steam 4
Vola[smile]: Better. Oh, that's so much better.
@fade out 3.0
@amb heart 0 2
@amb water 0 3
@wait 1.0
@bg red_room fade=0
@fire c1 10 112 1.0
@fire c2 306 112 1.0
@fx steam 0
@amb fire 0.4 2
@tint #e0c8c8
@show vola vola_sit 120 150
@show tobin tobin_kneel 146 162 left
@fade in 2.0
> The first time Tobin knelt to her, it had been because she told him to. He could not remember now when it had stopped being that.
> They did their planning in her rooms by the fire: grain supplies and garrison strengths and the depth of the river at Callow Ford, her bare feet resting on his shoulders as if he were a footstool.
> But he was not shy with her anymore. He spoke to her plainly now, though he still could not bring himself to say her name. It stuck in his throat every time, and she teased him mercilessly for it.
Vola: The Lirren council. Seven old men. They'll want to negotiate. I'd like to watch you negotiate with them.
Tobin[lord]: I'll negotiate. For about as long as it takes them to finish their first sentence.
Vola[laugh]: Oh, you are coming along. You are coming along beautifully.
> He looked up at her from between her knees, and he smiled her smile back at her.
@fade out 2.0
@bg guardroom
@fire gr 150 76 0.4
@amb fire 0.2 1
@tint #c8c0b8
@show holt holt_in 126 162
@show pell soldier 148 162 left
@show s2 soldier 186 162 left
@show s3 soldier 104 162
@portrait Holt holt
> It might have stayed private and strange and terrible, a thing behind a closed door. Then Pell opened his mouth.
Pell: She's a whore.
Pell: Well, she is. A thousand-year-old hellspawn whore. Him up there, too. Her lapdog. Her little tame stud. And he goes about the place like a lord, when he's nothing but her...
Holt[worried]: Pell.
@sfx boom
@show tobin tobin_lord 44 162 fade=0
@amb heart 0.7 0.2
@bpm 120
@tint #ffb0a0 0.5
> The door opened. Tobin stood in it, sleeves rolled to the elbow, the marks on his forearms deepening like iron heating in a forge.
Pell: Sir. Tobin. I didn't... I was only...
@move tobin 166 2.2
> He moved the way she did now: that same unhurried, rolling ease.
@portrait Tobin tobin_lord_cold
Tobin: Say it again.
Tobin: You meant it. Say it to my face. Or say it to hers. She told you what would happen. I was there, you know. Hanging from the ceiling. I heard every word.
@sprite pell soldier_kneel
> He lifted Pell out of his chair one-handed, as easily as lifting a cat, and set him down on his knees on the stone floor.
> There was an old cavalry saber on the wall. Tobin took it down and ran his thumb along the edge, and the steel began to glow a dull, sullen red.
Holt[worried]: Tobin. Lad. Don't.
> For a moment Holt saw it again: the face at the bottom of the well. Then there was only her smile, and eyes beginning to show a faint red glow at the very center, like embers.
Tobin: Corporal Pell. For slandering the Lady Vola Cloven in her own house, with her own wine in your belly. I find you guilty.
Pell: Please. Please, I have a mother...
@fade out 0.05 #000000
@sfx hiss
@wait 1.6
@hide pell fade=0
@fade in 1.2
> It was quick. The steel was so hot there was hardly any blood. Only a hiss, and a smell like a cauterized wound.
> He did that the way she would have, Holt thought, from a great distance. Exactly the way she would have done it.
Tobin[lord]: Kneel.
@sprite s2 soldier_kneel
@sprite s3 soldier_kneel
> It went into them the way her voice did. Holt felt something answer in his own blood, something old and animal that knew a master's voice. The others were already down.
@resist Stay standing.
@sprite holt holt_kneel
@sfx boom
> This, Holt thought. This is what happens to you.
> His knees touched the stone.
Tobin: There's going to be a war. The old king dies, and the young king dies, and then we go south over the mountains, and Lirren burns. And five men isn't an army.
Tobin: Holt. You know every man who ever served on this detail. Which garrison, which tavern. Which ones are desperate and which ones are in love with her.
Tobin[lord]: Aldous. Names.
@amb heart 0.3 2
> Holt gave him the names. It took nearly an hour.
> [i]Come north. She has need of you. There will be gold, and glory, and a place at her table. Come north, and bring every man you can find who is not afraid of fire.[/i]
Tobin: Clean that up. And get some rest. We march in the spring.
@hide tobin fade=0.8
@sfx bell
Vola: Oh, my sweet. I heard. I heard all of it.
Vola[laugh]: And here I thought you were only good for one thing.
@flash #ff6a2a 1.0 a=0.5
@amb fire 0.9 0.3
@sfx burst
> Every fire in the manor roared up at once.

# =====================================================================
@chapter Interlude | The Cellar
# =====================================================================
@bg red_room
@fire c1 10 112 0.5
@fire c2 306 112 0.5
@amb fire 0.15 2
@amb heart 0.35 2
@bpm 54
@tint #8a6a78
@vignette 1
@portrait Vola vola_soft
@breaths 600
~ Vola Cloven did not sleep. Sleep was for people who could stand to stop looking.
~ She lay with her chin propped on her hand and watched the boy breathe. In, and out. She had counted every one.
~ [i]Mine[/i], she thought. Mine, mine, mine. It was a lovely word. She rolled it around in her head like a sweet.
~ The lines on his skin glowed in the dark, rising and falling with his breath. Her lines. Her ink. Sometimes, in the long hours, she traced them all, one by one, just to make sure none had gone anywhere.
~ None had. Good. If one ever did, she would find out where, and burn it.
~ She would have liked to crawl inside his ribs and curl up there like a cat in a warm oven and never come out. She thought about it quite seriously, the practicalities of it, and put the idea aside for later.
~ He murmured in his sleep. A soft, blurred word.
@amb heart 0.6 0.2
@bpm 90
~ Was that her name? It might have been her name. It might have been some milkmaid behind some barn. Bett.
Vola[cold]: Say it again, my sweet. Whose name was that?
~ He sighed, and turned his face toward her, and did not wake.
~ She was not used to her heart. She had not noticed it in centuries. It had started up again sometime in the summer, at about the moment a sweet-faced soldier stepped forward out of a line in a barracks yard.
~ It made her want to do things. Tear things. Kiss things. Set a whole city on fire just to watch the light of it on his face.
~ Soon, she promised it.
@breaths off
@amb heart 0 2
@fade out 1.5
@bg cellar fade=0
@amb fire 0 1
@amb drone 0.3 2
@amb drip 0.45 2
@amb vola 0.2 4
@amb wind 0.15 2
@tint #ffffff
@fx snow_soft 0
@show aldric aldric 92 152
@show vola vola_robe_down 238 128 left
@glow torch 228 110 #ff8a3a 50 a=0.45 flicker
@fade in 1.5
> The cellar stairs went down a long way, under the house and under the lake, and the cold came up to meet her. She skipped down them barefoot, humming.
@move vola 196 1.2
@portrait Vola vola_laugh
> Aldric was awake. He was always awake when she came. He still looked sixty. She had seen to that. It was the age he had been when she got bored.
Aldric: You've a new one.
Vola: I have! Oh, Aldric. Oh, you should see him.
@move vola 150 0.6
Aldric: I can smell him on you.
Vola[smile]: He's sweet. He's so sweet. He killed a man for me in the snow and then he blushed when I looked at him. He reminds me of you. Before.
Aldric: Before you made me what I was.
Vola[pout]: Before I made you the greatest king who ever lived. You were magnificent. Don't be sour.
@amb vola 0 2
Aldric: I know what I was. And I know what you are. You'll build him up until there's nothing he can't burn. Then one day he'll bore you, and you'll put him on a shelf with the rest of us.
Vola[cold]: No. He's different.
Aldric: You said that about me. In that same red room. You say it about every one of us.
Aldric: Do you know what I've thought about, all these years in the dark? That one day you're going to be wrong. One day one of us is going to be just different enough to do the one thing you never see coming.
@wait 1.0
Aldric: And I hope I live to see it.
@sfx burst
@flash #ffffff 0.6 a=0.8
@shake 2 0.8
@glow bars 100 90 #fff0d0 90 a=0.6
@tint #ffd8c0 0.2
> The bars of his cell went white-hot from floor to ceiling. The ice behind him shrieked and ran.
@portrait Vola vola_furious
Vola: If anyone ever takes him from me... anyone, Aldric. A king or a god or a girl in a tavern or you.
Vola: I will unmake the world to get him back. I will burn it down to the bedrock and sift the ashes with my hands until I find him. Do you understand?
Aldric: Yes.
@unglow bars fade=1.5
@tint #ffffff 1.5
@portrait Vola vola_smile
Vola: Good. Goodnight, my love. Do try to stay warm.
@fade out 1.2
@bg red_room fade=0
@amb drip 0 1.5
@fire c1 10 112 0.5
@fire c2 306 112 0.5
@amb drone 0.1 2
@amb heart 0.4 2
@bpm 56
@tint #8a6a78
@fade in 1.5
@breaths 613
~ The boy was asleep, his open hand still reaching across the bed for the place where she had been. Something in her chest twisted so hard it hurt.
~ She fitted herself into the curve of his arm and laid her ear against his chest, and listened, the way she sometimes stood in a storm and listened for something underneath it.
~ She did not sleep. She stayed there, counting, until morning.
@wait 6
@breaths off
@fade out 3

# =====================================================================
@chapter Chapter Thirteen | The Last Night
# =====================================================================
@bg manor_ext
@fx snow_soft 0.5
@amb wind 0.4 2
@tint #a8a8c0
@show tobin tobin_lord 160 168
@portrait Tobin tobin_lord_cold
> Holt was gone one gray morning, three weeks before the end of winter.
> His bed was made up neatly, the blanket folded square. His tracks went down the black stone steps and across the frozen lake and away south. The snow had already begun to fill them in.
> Something moved in Tobin's chest, under the marks. He did not want to look at it too closely.
@bg guardroom
@tint #b0b8d0
@glow cold 160 110 #8aa8e0 110 a=0.3
@glow stub 150 146 #ffb04a 14 a=0.35 flicker
@amb wind 0.15 1
@amb drone 0.1 2
@amb holt 0.28 3
@amb room 0.2 2
@fx motes 0.3
@show tobin tobin_lord 60 162
> He went up to Holt's room anyway. He told himself it was to see what the old man had taken.
@explore actor=tobin min=20 max=300 hint="A D to move     E to look"
@spot door 30 "The door"
> Left unlatched. In five months Holt had never once left a door unlatched behind him.
~ He meant it to be found open. He meant for someone to come up here and stand in it.
@spot table 160 "The table"
> A tin cup, rinsed and turned upside down to dry. A stub of candle. And Holt's flask: the dented one they had passed back and forth across a bed at an inn, a lifetime ago. Still half full.
@choice
* Take it.
  > He put it inside his coat. It lay there against the marks, cold. It stayed cold.
  @set holt_flask
* Leave it.
  > He left it where it was. It wasn't his.
  ~ It had never been his. That was the whole point of it.
@end
@spot bed 284 "The bed" exit
> The blanket folded square, the way the old sergeants teach it, corners sharp enough to cut. A soldier's goodbye. [i]I was here. I left it in good order.[/i]
~ He didn't say goodbye. Fine. That was fine.
@amb holt 0 3
@amb room 0 2
@endexplore
@bg small_hall
@fire sh 270 146 1.2
@amb wind 0 1
@amb fire 0.3 1
@tint #ffffff
@show vola vola_velvet 120 162
@show tobin tobin_lord 160 162 left
@portrait Vola vola
Tobin: He's gone. Holt. In the night. South, toward the capital.
Vola: Mm. I know. I opened the door for him.
Vola: Not literally. But the stairs didn't creak, and the dogs didn't wake, and the lake held his weight all the way across. Did you think that was luck?
Vola[laugh]: Let him run to the capital and tell them all what's coming. Let them man the walls and sharpen their swords and pray. It's so much more fun when they know.
Vola[smile]: You're angry. Look at you. Is it because he left, or because he left without saying goodbye?
Tobin: Neither.
Vola: Come upstairs. We march in three weeks. And I don't intend to waste a single night of them.
@fade out 2.0
@bg red_room fade=0
@fire c1 10 112 1.2
@fire c2 306 112 1.2
@fx embers 0.6
@amb fire 0.4 2
@amb heart 0.3 2
@bpm 80
@tint #ffffff
@show chain chain 170 115
@show tobin tobin_lord 170 162
@show vola vola_robe_down 120 162
@fade in 2.0
> On the last night of winter, the red room was hot, the way it always was. The air shimmered and smelled of cloves.
> She did not let him touch her at first. She never did. She liked to make him wait.
@move vola 214 4.0
> She walked around him in a slow circle, just looking, the way she had looked at him over the rim of the copper tub a lifetime ago, when he could not lift his eyes from his boots.
> He could lift them now. He watched her the whole way around.
@move vola 130 3.0
@face tobin left
Vola[smile]: Do you remember the first night? When I climbed into your bed and you lay there stiff as a plank, thinking so loudly about how much trouble you were in?
@if seen_wall
Vola[laugh]: And before that. Your hand on the wall between us. I lay in the water and felt it there, an hour at least. Like a moth on a lamp.
@endif
Tobin[lord]: I remember.
Vola: You were sweet. I liked you sweet.
Vola[smile]: I like you better now.
@glow marks 170 140 #ff3a1a 40 a=0.4 flicker
@amb heart 0.5 1
@bpm 100
> She undid his shirt one button at a time, and laid both palms flat against his chest, and the whole room seemed to pulse with heat, once, like a great heart beating.
Vola[laugh]: Still? After all this time? I barely touch you and you light up like a bonfire. Good. I'd be very cross if you ever stopped.
> He could not wait anymore. He did not try.
> He picked her up. She was so light, this woman who had burned cities and outlived kings. He carried her to the bed.
@fx embers 1.6
@amb fire 0.8 2
@tint #ffc0b0 2
@glow marks 170 140 #ff6a2a 70 a=0.55 flicker
Vola[soft]: Say it.
> He knew what she meant. He had known for weeks. He had never once managed it.
@choice
* Vola.
@end
@sfx bell
Tobin[lord]: Vola.
> The first time. Her name, in his mouth, low and rough and certain.
> Every time he said it she shuddered as if he had struck her.
> She was saying his name too, over and over, as though she had been starving for the sound of it, and he understood with a sweet, dizzy shock that she had been waiting for this as long as he had.
@amb heart 0.8 2
@bpm 120
@fade out 3.0 #ff3a1a
@amb heart 0 2
@wait 1
@bg manor_ext fade=0
@tint #6a6080
@fx snow_soft 0.5
@fx embers 0
@amb wind 0.3 1
@amb fire 0 2
@glow beacon 172 22 #ffe0a0 120 a=0.8 flicker
@glow beacon2 172 22 #ff3a1a 260 a=0.4 flicker
@fade in 3.0 #000000
> Far below, in the frozen courtyard, the gathered army of the north looked up at the tallest tower and saw it blazing like a beacon against the night, so bright it lit the snow for a mile around.
> The old soldiers among them crossed themselves and looked away.
> It burned like that until dawn.
> In the morning, they marched.

# =====================================================================
@chapter Chapter Fourteen | The Siege
# =====================================================================
@bg hill_city
@amb wind 0.3 2
@amb drone 0.4 3
@amb rumble 0.3 3
@tint #ffffff
@show vola vola_velvet 210 146
@show tobin tobin_war 180 148
@portrait Tobin tobin_war
> The capital fell in a single day.
> It should not have. High walls, old walls. Four thousand men, cannon on the towers, iron gates never once breached.
> And warning: Aldous Holt had stumbled through the north gate eleven days before, half dead, and told the young king everything.
> The king had summoned every mage left in the kingdom into the hall of the throne and barred the doors behind them. They had not come out again.
> It did not matter. Vola had built those walls. She knew where they were weak, because she had made them weak, on purpose, in places only she would ever think to look.
> They came out of the north on the first day of spring. A thousand men.
> And around them, her host: the iron-skinned things in their hundreds, things that flew on wings like burnt leather, things with no shape at all but a heat-shimmer and a smell of sulfur.
> It was the hill from the portrait. Tobin knew it the moment he saw it.
@portrait Vola vola_velvet
@sprite vola vola_fire
@sfx burst
@shake 2 1.5
@amb rumble 0.8 1
@flash #ff6a2a 1.0 a=0.6
> She lifted her hands. The river gate melted, the great iron doors sagging and running like candle wax.
@sfx boom
@shake 4 2.0
@bg hill_burn keep fade=2.0
@fx ash 1.0
@fx sparks 0.6
@amb fire 0.6 2
> The wall to the east slumped and slid into the river, exactly where she had told Aldric to lay the stones badly seventy years ago. And the demons poured through the breach.
@walk player=tobin_war layers=street_wide:1 length=760 ground=152 speed=48 hint="hold D or -> to charge" fade=1
@at 0
@fx sparks 1.6
@fx ash 1.4
@amb fire 0.9 1
@amb rumble 0.9 1
@amb heart 0.6 1
@bpm 150
@tint #ffc0a8 0.1
@at 30
> Tobin led them, a sword in his hand glowing red from hilt to point. The men behind him roared his name.
@at 150
@sfx boom
@shake 3 0.6
@flash #ffd08a 0.3 a=0.5
> The defenders broke in front of him like water in front of a ship's prow.
@at 300
@sfx boom
@shake 4 0.8
@flash #ffffff 0.4 a=0.6
> A cannon on a tower exploded in a great white bloom as one of the winged things dropped onto it.
@at 450
> The marks drank every drop of blood that touched him, until he glowed like a forge and could feel no pain at all. Only the heat and the strength and the wild, roaring, bottomless joy of it.
@at 620
@sfx boom
@shake 3 0.6
@flash #ff3a1a 0.3 a=0.5
@endwalk
@bg hill_burn
@fx ash 1.2
@fx sparks 0.8
@amb heart 0.3 1
@amb rumble 0.5 1
@show vola vola_fire 210 146
@portrait Vola vola_wild
~ On the hill, Vola Cloven could not stand still.
~ She had tried. She had planted her bare feet in the grass and told herself to watch like a queen. That lasted about as long as the river gate.
@move vola 150 2.5
@move vola 230 3.0
~ There. There he was, a small burning figure at the head of the charge, going through them like a scythe through wheat. Her marks. Her ink. Her boy.
~ Every man who fell in front of him, she felt. Every drop the marks drank came up the hill and into her, hot and sweet, and her knees went weak with it.
~ A soldier on the walls put a crossbow bolt into Tobin's shoulder. She found the man in her mind and set him alight from a mile away without turning her head.
~ Nobody hurt her boy. Nobody but her.
@whisper Come back to me.
@whisper Now.
@show tobin tobin_war 100 148 fade=1.0
@move tobin 196 2.5
> He came back to the hill because she called him. She was standing at the top, watching the city burn, and she was shaking.
Vola: Oh. Oh, look at it. Look at it, Tobin. Look what you've done.
> She took two steps down the hillside and grabbed the front of his scorched coat and dragged him down to her. There was nothing sweet in it, nothing teasing. It was hunger, a thousand years of it.
@fade out 2.0 #2a0006
@amb heart 0.7 1
@bpm 130
@wait 2.0
> Below them the city burned, and she pulled him down into the grass above it, under the black sky, and the rest of it was hers.
@amb heart 0 3
@wait 1.5
@fade in 2.0
@hide tobin fade=0
@show vola vola_rags 210 146
> She had her fill of him a little before sunset. She rose and stretched, slow and luxurious, and looked down at the burning city, and smiled.
Vola[wild]: My turn.
@move vola 330 4.0
> And she walked down the hill into the fire.
> In the cave she had been tidying up. At the inn she had been jealous. At the pass, annoyed. Now, for the first time, she was simply enjoying herself, and the difference was the difference between a candle and a forest fire.
@fx sparks 2.0
@flash #ff6a2a 2.0 a=0.6
@sfx burst
@amb fire 1 1
> Where she went, nothing stood up again.
> By full dark, it was over.
@fade out 2

# =====================================================================
@chapter Chapter Fifteen | The Throne
# =====================================================================
@bg throne_hall
@amb rumble 0.15 1
@amb fire 0.3 1
@amb drone 0.45 2
@fx ash 0.4
@glow tglow 266 96 #ffb04a 60 a=0.14 flicker
@show tobin tobin_war 206 160 left
@portrait Tobin tobin_war
@portrait Holt holt_hurt
> Tobin rode up to the palace at midnight. He walked the length of the great hall through the rows of his kneeling soldiers, and he did not sit on the throne. Not yet.
@show king king_kneel 130 160 fade=0.8
> They brought the king to him first: a soft, worried, ordinary face, a face for treaties and new bridges. Barefoot, in his nightshirt, shaking.
King: You're one of hers. Like my father.
@show holt holt_hurt 96 160 fade=0.8
@move holt 166 1.5
> They brought the second prisoner in behind him. Bloody. One eye swollen shut, his arm hanging wrong, a burn across one side of his face.
> He had stood on the walls and fought to the very end. It had taken three of them to put him on his knees.
> The two of them looked at each other. The burned old soldier, and the thing that had been Tobin Marsh.
Tobin: Hello, Aldous.
> Holt did not answer. He looked for a long time, the way a man looks at the house he grew up in after it has burned. Then he looked away, at the empty throne, and something moved in his face that Tobin could not read.
@sfx boom
@amb fire 0.7 1
@fire carpet1 40 168 1.2
@fire carpet2 90 164 1.2
@show vola vola_rags 10 164 fade=1.0
@move vola 240 4.5
@portrait Vola vola_bloody
> The fire came in first. It always came in first now. Then she came walking up between the lines of flame, barefoot on the red carpet, and every head in the hall bowed.
> Ruined and radiant. Soot to the knees and blood to the elbows. She looked like a woman walking home at dawn from the best night of her life.
Vola[smile]: Oh, how lovely. You've brought me presents.
King: Lady Cloven. My father told me about you, when I was a boy. That you were the most beautiful thing he had ever seen. And the most terrible.
King: That on the night of his crowning you sat on that throne before he could, and made him kneel at your feet to receive his crown.
King: It's yours. It always was. I've known it for thirty years, sitting there with your shadow on it. So sit on it. Take it. Let it be done.
@wait 0.8
> Beside the king, Tobin saw Holt go still.
Vola[smile]: In a moment. I'd like to watch something first.
@face vola left
Vola[cruel]: Tobin, my sweet. Kill them. The king first, I think. So that Aldous can watch.
@amb heart 0.6 0.5
@bpm 110
@choice
* ~Hesitate.
* Draw the sword.
@end
> He had expected to hesitate. Some part of him had been waiting, all the way up the hall, for the boy at the bottom of the well to reach up and catch his hand.
> The moment came, and he did not.
@fade out 0.05 #000000
@sfx hiss
@wait 1.4
@hide king fade=0
@fade in 1.0
> It was not a fight. It was a soft, frightened, ordinary man on his knees in his nightshirt, who had built bridges. It was cruelty, pure and simple and chosen.
> And the marks knew the difference. They drank the cruelty along with the blood, and for one dizzying moment he understood her completely. He was not watching her anymore. He was inside it.
Vola[wild]: Oh. Oh, yes. Look at you.
@amb heart 0.4 1
@bpm 70
Holt[hurt]: Lad.
Tobin[war]: Don't.
Holt[hurt]: I'm going to. You told her once you wanted someone waiting at home, when it was all done. She called you dull for it.
@amb holt 0.3 2
Holt[hurt]: I'd have waited, lad. If you'd wanted. I'd have been that, for you. I've no one else.
> Tobin's hand was shaking on the hilt.
Vola[cold]: Tobin. Now, please.
@choice
* ~Hesitate.
* ...
@end
@fade out 0.6 #000000
@amb heart 0.8 0.2
@bpm 40
@wait 1.0
> Holt did not cry out. He caught hold of the blade with his good hand and pulled himself forward along it, close, closer, until his breath was hot on Tobin's ear.
Holt[hurt]: [color=#ffffff]The throne, lad. The mages. They wove it for her. For eleven days.[/color]
Holt[hurt]: [color=#ffffff]Get her on the throne.[/color]
@amb heart 0 0.1
@wait 1.5
@hide holt fade=0
@fade in 2.0
@tint #b8b0c0 1
@amb holt 0 4
> The marks drank Holt too.
> Not cruelty, this time. Something they did not know what to do with. Five months of walking side by side in the mud. A flask passed across a bed. A knife cutting him loose. [i]I'd have waited, lad.[/i]
> It hit the cruelty already there, and it was like water thrown on hot iron.
@sfx hiss
@shake 1.5 0.5
> Something in Tobin's chest cracked.
@if holt_flask
> Inside his coat, against his ribs, Holt's flask was still cold. It had been cold all the way south.
@endif
@portrait Tobin tobin_break
@whisper What have you done.
@whisper What have you done.
@whisper What have you done.
Vola[wild]: Beautiful. Oh, my sweet. You didn't even flinch. You're going to be better than all of them.
Vola[smile]: Well. Why not? For old times' sake.
@move vola 260 3.5
@amb heart 0.5 1
@bpm 60
> She started up the steps of the dais. Not hurrying. Hips swaying, the way they had swayed ahead of him through the snow on the very first day.
> She reached the top. She turned, and looked out over the hall, and smiled her smile.
> And then she stopped. A faint crease between her brows, as if she were listening for something underneath the storm.
> She did not sit.
> She took one step back from it.
@amb heart 1.0 0.1
@bpm 170
@prompt MOVE.
@sfx boom
@shake 4 0.6
@move tobin 258 0.6
@amb tobin 0.35 0.5
> It was not her fire, and it was not the marks. It was older than that. It was the thing in him that had said [i]someone waiting at home[/i] in the steam of a copper bath, and been called dull.
@if seen_door
> The thing that had stood in a cold inn room with its hand on the latch, once, and taken it away.
@endif
> He hit her at the top of the steps and drove her backward and down with all the terrible strength she had poured into him over that whole long winter.
> She came down onto the throne of the kingdom she had built, hard, and he came down with her.
@amb heart 0 0.1
@flash #ffffff 3.0 a=1
@sfx bell
@unfire
@amb fire 0 0.2
@amb rumble 0 0.5
@amb choir 0.7 2
@fx none
@hide tobin fade=0
@hide vola fade=0
@unglow tglow fade=0
@bg throne_bound fade=0.5
@fx runes 1.0
@tint #ffffff
@glow throne 266 104 #e8f0ff 90 a=0.6 flicker
> The throne woke up.
> Every rune hidden in the grain beneath the gilt, laid there over eleven frantic days and nights, blazed up white. Not red. Not gold. A cold, clean, terrible white, like frost on a winter morning.
@amb tobin 0 1
@cg cg_bind 0.8
> It came up like chains. Like roots. It bound her wrists to the arms of the throne, and her waist, and her throat.
> And it bound Tobin too, because his body was against hers and his marks were written in her ink, and the throne could not tell where one of them stopped and the other began.
@sfx boom
@shake 5 2.5
@flash #ff2a1a 0.5 a=0.6
> Vola screamed. It shook the hall. It shook the city.
> All over the capital, every fire still burning leapt up a hundred feet into the night, and then, all together, went out.
@sfx hiss
@vignette 1 1
> In the sudden blackness the only light left in the world was the white blaze of the throne, and the red of her eyes, an inch from his.
@portrait Vola vola_furious
Vola: What have you done?
> He could not have told her. He understood, distantly, that he was never going to be free of her now. Not in this life, and perhaps not in any other.
> He had wanted her since the first day in the snow, and now he had her, and she had him, and that was all there was ever going to be.
@portrait Vola vola_laugh
@amb vola 0.2 3
> Slowly, impossibly, the rage drained out of her face. Her lips curved. Her eyes went heavy and dark. And Vola Cloven began, softly, to laugh.
Vola: Oh, my sweet. Oh, Tobin.
Vola: And here I thought you were dull.
@fade out 4.0 #ffffff
@amb choir 0.2 4

# =====================================================================
@chapter Chapter Sixteen | The Red King
# =====================================================================
@bg cellar_dark
@amb choir 0 1
@amb drip 0.5 2
@amb wind 0.25 2
@amb drone 0.2 3
@tint #8090b0
@show aldric aldric_kneel 92 152
@portrait Aldric aldric
> Far to the north, under the frozen lake, in the dark, an old man opened his eyes.
> The wards had gone out.
> He felt it: the cold. Not her careful, sorcerous cold. Ordinary cold, a winter night's cold, seeping in through the stone. And with it, something he had not felt in so long that he did not recognize it at first.
> His age.
@shake 0.5 2
> It came back to him all at once, like a debt called in. Thirty years in a single long breath. He was an old, old man, and he could feel how little time he had left.
> He did not waste it.
@sprite aldric aldric
@move aldric 220 6.0
@amb drip 0 1
@bg manor_dark
@amb wind 0.3 2
@show aldric aldric 60 162
@show f1 favorite 140 162 left
@show f2 favorite 200 162 left
@show f3 favorite 250 162
> The fires were out, every one. The iron-skinned things were gone, back through whatever doors she had called them out of.
> Only the men were left. Her old favorites, standing in the dark halls where they had stood when the fires died, staring at their own hands. The gray marks on their throats fading to nothing as he watched.
Old man: Sire?
> He knew that one. He had known him seventy years ago, on a battlefield, before she found either of them.
> He should go. Every hour counted now. But he had not seen these rooms in thirty years.
@explore actor=aldric min=20 max=300 speed=26 hint="A D to move     E to look"
@spot king 114 "A king in a red cloak"
> A king in a red cloak, one hand on his sword. He had worn that cloak. He remembered the weight of it on the night she sat on his throne before him and made him kneel to be crowned.
> He did not need the face to know whose it was. It was a hole.
@if seen_king
~ Someone had stood here not long ago and looked at this one last of all. There were boot-prints in the soot, a soldier's, turned toward it.
@endif
@spot others 207 "The other portraits"
> Generals. Warlords. Kings. In the dark, with no fire behind them, the burned places were only holes. Only canvas, and old stone.
@if hall_looked>=2
~ Not ghosts after all. Only men she had finished with.
@endif
@spot newest 254 "The newest"
> A young soldier in a plain coat, no face. And beside it, on a hook, one more: a young man in black and red, cut like a lord.
> It still had its face.
~ She had not finished with that one. She never would, now.
@spot stairs 300 "The stairs up"
> He went up as far as the soldiers' rooms, slowly, one hand on the wall.
@if holt_flask
> One room had a bed folded square, the corners sharp enough to cut. Nothing else.
@else
> One room had a bed folded square, the corners sharp enough to cut, and on the table a dented tin flask, half full. Nobody had touched it all winter.
> He took it with him. He could not have said why.
@set aldric_flask
@endif
@spot doors 22 "The doors" exit
Aldric: Help me. I have to get to the capital.
@endexplore
@fade out 2
@bg lirren fade=0
@tint #ffffff
@amb wind 0 2
@amb drone 0.1 2
@fx motes 0.4
@fade in 2.5
> It took him nineteen days. He saw the army on the road: scattered across the whole north of the kingdom in ones and twos, walking home. Not one of them, as far as Aldric ever heard, ever spoke of that winter again.
> South of the mountains, in the little green kingdom of Lirren, the vineyards came into leaf that spring the way they always had.
> A traveler came over the pass in early summer with a wild story about a war that had been meant for them, and a sorceress, and a city burned in a day. Nobody in Lirren believed a word of it.
> Why would they? They had not had a war in three hundred years.
@fade out 2
@fx motes 0
@walk player=aldric layers=hall_wide:1 length=720 ground=158 speed=14 fade=1 hint="hold D or -> to walk"
@at 0
@amb choir 0.25 3
@amb wind 0.1 2
@tint #ffffff 0.1
@at 20
> The capital was a ruin, black and broken and quiet. He went in alone.
@at 150
> The great hall was dark. They had not dared to light so much as a candle. The only light came from the far end, a cold clean white like moonlight on snow.
@at 330
> His son was lying at the foot of the steps, laid out properly, hands folded. And beside him, an old soldier with a burned face whom Aldric did not know.
@at 480
> He knelt. He had last seen the boy at nineteen, on the morning he rode north with her and never came back. He had not said goodbye. She had not let him.
@at 600
> He wept. Not the way he had wept in the cellar, for her amusement. Silently, the way a man weeps when there is no one left to see.
@endwalk
@bg throne_bound
@fx runes 0.8
@glow throne 266 104 #e8f0ff 90 a=0.5 flicker
@show aldric aldric 150 160
> They were there, the two of them, bound in the white light. Wound together so tightly they looked like a single creature.
> But her eyes were open. He saw the red of them through the white. He saw them see him, and know him.
> He did not speak to her. He had spoken to her enough, in the dark under the lake, for thirty years.
@face aldric left
> He knew her magic. He had stood beside her for forty years. And the throne would break. Not soon. But it was wood and gilt and hurried runes, and she was a thousand years old, with nothing in the world to do now but push against it.
> So they did not build the next wards on the throne. They built them on the room.
@sfx boom
@shake 1 0.5
@wait 0.8
@sfx boom
@shake 1 0.5
> Runes in every stone, cut deep and filled with silver. The windows walled up. The great doorway filled, course by course.
@face aldric right
Aldric: The throne may break. One day. I know it. You know it.
Aldric: But the room never will. Whatever comes off that chair, it comes off into this room, and it stays here. For as long as there are stones.
> Nothing answered him.
@sfx boom
@shake 2 0.8
@fade out 0.1 #000000
@amb choir 0 0.1
@wait 1.5
@bg crypt fade=0
@amb drone 0.15 2
@amb holt 0.3 3
@tint #ffffff
@fade in 2.0
> Aldric the Red King died nine days later, in a narrow bed in a borrowed house at the edge of the ruined city.
> He was buried beside his son. At his own request there was a third grave beside them, for an old soldier named Aldous Holt.
> Aldric had never met him. But he had asked what the man had done, at the end, and they had told him, and he had said that was reason enough.
@if aldric_flask
> On the third grave, at his order, they left a dented tin flask, half full. Nobody in the city knew whose it had been. Aldric did, by then.
@endif
@if holt_flask
> There was nothing of the soldier's to bury with him. What there was had gone into the sealed hall, cold, against the ribs of the man who had taken it.
@endif
@title No one ever lit a fire in the great hall again.
@fade out 3

# =====================================================================
@chapter Epilogue | Stay Close
# =====================================================================
@bg sealed fade=0
@amb choir 0.5 3
@amb drone 0.15 3
@fx runes 0.6
@tint #ffffff
@portrait Vola vola_furious
@portrait Tobin tobin_lord_cold
@cg cg_bind 0.1
@fade in 4.0 #ffffff
> Inside the room, there was no time. Only the white light, steady and endless as starlight. Only the throne. And the two of them on it, wrist to wrist and heart to heart.
@shake 2 1.5
@flash #ff3a1a 0.6 a=0.4
> For a long while, at the beginning, she fought. She raged. She screamed until the light shook. She cursed him in every language she had ever learned, and there were a great many of them.
@shake 2 1.5
@flash #ff3a1a 0.6 a=0.4
> Her teeth found his shoulder once, and the marks on his skin drank the blood.
> That was when he understood. The marks were hers. They had always drunk whatever touched them. And the throne was drawing the fire out of her, every hour, and there was only one place for it to go.
> Into the light. And through the light, into him.
> He felt himself growing stronger, while she grew tired.
@wait 2
> And at last, a long, long time later, she stopped fighting.
@cg cg_stay 3.0
@amb choir 0.3 3
> After a while, she lifted her head. The same face. But the fire in her eyes had banked low, the way a hearth banks at the end of a long night. In its place, something he had never seen there.
> Something waiting to be told what to do.
@portrait Vola vola_soft
Vola: Tobin.
@still 7 ( wait )
> He looked at her, the way she had looked at him over the rim of the copper tub, long and slow and missing nothing. He let her feel it. He let her wait.
> He had learned waiting from the best teacher in the world.
Tobin: Say it properly.
> Fury, and astonishment, and something dark and sweet beneath them both. For a long moment he thought she would refuse.
> Then she lowered her eyes.
@amb choir 0.8 1
@sfx bell
Vola: My lord.
@flash #ffffff 2.5 a=1
@glow blaze 160 100 #ffffff 200 a=0.5 flicker
@cg off 0.6
> And the marks on his body blazed up so bright that outside, in the dark ruined city, masons looked up at the sealed walls of the palace and saw white light leaking through the seams, and crossed themselves, and looked away.
@unglow blaze fade=3
@cg cg_stay 2.0
@amb vola 0.35 4
@portrait Vola vola_laugh
~ Inside, where he could not see, Vola Cloven was screaming with joy.
~ He had simply sat there and let her rage herself hoarse, the way she had once let him whimper on a bed in an inn. Patient. Unbothered. Watching.
~ That was what had done it. Not the binding. The watching.
@whisper My lord.
~ My lord. Her own mouth had said it. Not kings, not gods, not the things she had called up out of the dark had ever pulled those words out of her.
~ She wanted to kill him for it. She wanted to kiss him until neither of them could breathe. And more than anything she had wanted in her long life, she wanted to see what he would do next.
~ Aldric had been right. One of them had been different.
~ Her fire was draining into him, steady as a tide. In a hundred years he would have all of it.
~ [i]Good[/i], she thought. Take it. Take everything. Let me see how you burn.
~ She decided she was going to be very bad at kneeling for a very long time. She already knew exactly how he would look at her when she was.
@wait 1.5
@amb vola 0 4
> Somewhere far above, the world went on. Kings were crowned in another hall, and died, and were forgotten.
> The capital was rebuilt. Children grew up hearing the old story of the sealed hall and did not believe it. In Lirren, the vineyards came into leaf every spring.
> Inside, in the white light, on the throne of a kingdom that had forgotten them, Tobin Marsh drew Vola Cloven close against his chest and laid his marked hand on the back of her neck.
@if coat_held
> The way a boy on an inn bench had once held her coat: with both arms, as if it might get cold.
@else
> The way a boy on an inn bench had once folded her coat: carefully. Sleeves in, collar square. A thing worth keeping.
@endif
@amb choir 0.4 3
@vignette 1 2
Tobin: Stay close to me now.
@wait 1.0
> And she did.
@fade out 5.0 #000000
@amb off 5
@wait 2
@credits
