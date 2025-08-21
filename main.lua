push =require 'push'

Class = require 'class'

require 'Ball'

require 'Paddle'

WindowHeight = 720
WindowWidth = 1280

VirtualHeight = 243
VirtualWidth = 432

PaddleSpeed = 200

function love.load()
    love.graphics.setDefaultFilter('nearest','nearest')

    seed = os.time()
    math.randomseed(seed)


    ourFont = love.graphics.newFont('font.ttf',8)

    victoryFont = love.graphics.newFont('font.ttf',16)

    scoreFont = love.graphics.newFont('font.ttf',32)

    fpsFont = love.graphics.newFont('font.ttf',8)

    love.graphics.setFont(ourFont)

    sounds = {
        ['ball_collide'] = love.audio.newSource('sounds/Blip_Select.wav','static'),
        ['score'] = love.audio.newSource('sounds/Explosion.wav','static')
    }

    push:setupScreen(VirtualWidth,VirtualHeight,WindowWidth,WindowHeight, {
        fullscreen =false,
        resizable = true,
        vsync = true
    })

    player1Score = 0
    player2Score = 0

    player1 = Paddle(10,30,5,20)
    player2 = Paddle(VirtualWidth-15,VirtualHeight-30,5,20)

    ball = Ball(VirtualWidth/2-2,VirtualHeight/2-2,4,4)
    
    gameState = 'start'

    servingPlayer = math.random(1,2)

    victoryPlayer = 0

    love.window.setTitle('pong')
end

function love.resize(w,h)
    push:resize(w,h)
end

function love.update(dt)

    if love.keyboard.isDown('w') then
        player1.dy = -PaddleSpeed
    elseif love.keyboard.isDown('s') then
        player1.dy = PaddleSpeed  
    else
        player1.dy = 0
    end

    if love.keyboard.isDown('o') then
        player2.dy = -PaddleSpeed
    elseif love.keyboard.isDown('l') then
        player2.dy = PaddleSpeed   
    else 
        player2.dy = 0
    end
  
    if gameState == 'serve' then
        if servingPlayer == 1 then
            ball.dx = math.random(100,150)
        else
            ball.dx = -math.random(140,200)
        end

    elseif gameState == 'play' then
        ball:update(dt)

        if ball:collides(player1) == true then
            sounds['ball_collide']:play()
            ball.dx = -ball.dx*1.03
            ball.x = player1.x+ball.width+1
            if ball.dx > 0 then
                ball.dy = math.random(10,150)
            else
                ball.dy = -math.random(10,150)
            end
            --player1.height = player1.height/1.03
        end
    
        if ball:collides(player2) == true then
            sounds['ball_collide']:play()
            ball.dx = -ball.dx * 1.03
            ball.x = player2.x-ball.width
            if ball.dx > 0 then
                ball.dy = math.random(10,150)
            else
                ball.dy = -math.random(10,150)
            end
            --player2.height = player2.height/1.03

        end
    
        if ball.y <= 0 then
            sounds['ball_collide']:play()
            ball.dy = -ball.dy
            ball.y= 0
        end
    
        if ball.y > VirtualHeight -ball.width then
            sounds['ball_collide']:play()
            ball.dy = -ball.dy
            ball.y= VirtualHeight- ball.width
        end

        if ball.x<=0-ball.width then
            ball:reset()
            sounds['score']:play()
            gameState = 'serve'
            servingPlayer = 1
            player2Score = player2Score+1
        end

        if ball.x>= VirtualWidth then
            ball:reset()
            sounds['score']:play()
            gameState = 'serve'
            servingPlayer = 2
            player1Score = player1Score+1
        end

        if player1Score >= 10 then
            gameState = 'win'
            victoryPlayer = 1
        elseif player2Score >= 10 then
            gameState = 'win'
            victoryPlayer = 2
        end
    end

    player1:update(dt)
    player2:update(dt)
end



function love.keypressed(key)
    if key == 'escape' then
        love.event.quit()
    elseif key == 'enter' or key == 'return' then
        if gameState == 'start' then
            gameState = 'serve'
        elseif gameState == 'serve' then
            gameState ='play'
        elseif gameState == 'win' then
            gameState = 'serve'
            ball:reset()
            player1Score = 0
            player2Score = 0
            if victoryPlayer == 1 then
                servingPlayer = 2
            else
                servingPlayer = 1
            end
        end
    end
end



function love.draw()

    push:apply('start')

    love.graphics.clear(173/255,216/255,255/255,1)
    --Setting BAckground Color
    love.graphics.setFont(ourFont)
    if gameState == 'start' then
        love.graphics.printf('Welcome to pong',0,20,VirtualWidth,'center')
        love.graphics.printf('Press enter to decide server',0,30,VirtualWidth,'center')
    elseif gameState == 'serve' then
        if servingPlayer == 1 then
            love.graphics.printf("Player one's serve",0,20,VirtualWidth,'center')
            love.graphics.printf('Press enter to serve',0,30,VirtualWidth,'center')
        else
            love.graphics.printf("Player two's serve",0,20,VirtualWidth,'center')
            love.graphics.printf('Press enter to serve',0,30,VirtualWidth,'center')
        end
    elseif gameState == 'win' then
        if victoryPlayer == 1 then
            love.graphics.setFont(victoryFont)
            love.graphics.printf("Player one won",0,20,VirtualWidth,'center')
            love.graphics.setFont(ourFont)
            love.graphics.printf('Press enter to restart',0,40,VirtualWidth,'center')
        else
            love.graphics.setFont(victoryFont)
            love.graphics.printf("Player two won",0,20,VirtualWidth,'center')
            love.graphics.setFont(ourFont)
            love.graphics.printf('Press enter to restart',0,40,VirtualWidth,'center')
        end
    end
    
    love.graphics.setFont(scoreFont)
    love.graphics.print(tostring(player1Score),VirtualWidth/2 - 50,VirtualHeight/3)
    love.graphics.print(tostring(player2Score),VirtualWidth/2 + 30,VirtualHeight/3)

    --Test
    displayFps()

    love.graphics.setColor(1,1,1,1)

    -- making ball
    ball:render()

    --left paddle
    player1:render()

    --right paddle
    player2:render()

    push:apply('end')
end

function displayFps()
    love.graphics.setFont(fpsFont)
    love.graphics.setColor(190/255,230/255,255/255,1)
    love.graphics.print('FPS:'..tostring(love.timer.getFPS()),10,10)
end