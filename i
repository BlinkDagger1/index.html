<!DOCTYPE html>
<html lang="ru">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no">
    <title>CS Mobile</title>
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
            user-select: none;
            -webkit-tap-highlight-color: transparent;
        }
        
        body {
            background: #1a1a1a;
            display: flex;
            justify-content: center;
            align-items: center;
            min-height: 100vh;
            font-family: Arial, sans-serif;
            touch-action: pan-y pinch-zoom;
        }
        
        #game-container {
            width: 100%;
            max-width: 400px;
            height: 80vh;
            background: #2a2a2a;
            border-radius: 20px;
            padding: 20px;
            box-shadow: 0 10px 30px rgba(0,0,0,0.5);
            display: flex;
            flex-direction: column;
            gap: 15px;
        }
        
        #game-canvas {
            width: 100%;
            height: 50%;
            background: #3a3a3a;
            border-radius: 15px;
            position: relative;
            overflow: hidden;
            border: 2px solid #4a4a4a;
        }
        
        #game-canvas canvas {
            width: 100%;
            height: 100%;
            display: block;
        }
        
        #stats {
            display: flex;
            justify-content: space-between;
            color: white;
            font-size: 18px;
            font-weight: bold;
            padding: 10px;
            background: #333;
            border-radius: 10px;
        }
        
        .stat-item {
            display: flex;
            align-items: center;
            gap: 5px;
        }
        
        .stat-icon {
            width: 24px;
            height: 24px;
            background: #444;
            border-radius: 50%;
            display: inline-block;
        }
        
        #controls {
            flex: 1;
            display: flex;
            flex-direction: column;
            gap: 15px;
        }
        
        #movement-controls {
            display: grid;
            grid-template-columns: repeat(3, 1fr);
            gap: 10px;
            margin-bottom: 10px;
        }
        
        .move-btn {
            background: #444;
            color: white;
            border: none;
            border-radius: 15px;
            font-size: 24px;
            padding: 20px;
            cursor: pointer;
            box-shadow: 0 5px 0 #222;
            transition: all 0.1s;
            touch-action: manipulation;
            font-weight: bold;
        }
        
        .move-btn:active {
            transform: translateY(5px);
            box-shadow: none;
        }
        
        #action-controls {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 15px;
        }
        
        .action-btn {
            background: #ff4444;
            color: white;
            border: none;
            border-radius: 15px;
            font-size: 20px;
            padding: 20px;
            cursor: pointer;
            box-shadow: 0 5px 0 #aa2222;
            transition: all 0.1s;
            touch-action: manipulation;
            font-weight: bold;
        }
        
        .action-btn:active {
            transform: translateY(5px);
            box-shadow: none;
        }
        
        .reload-btn {
            background: #44aa44;
            box-shadow: 0 5px 0 #226622;
        }
        
        #aim-area {
            width: 100%;
            height: 40px;
            background: #333;
            border-radius: 10px;
            display: flex;
            justify-content: center;
            align-items: center;
            color: white;
            font-size: 20px;
            letter-spacing: 10px;
            margin-bottom: 10px;
        }
        
        #crosshair {
            color: red;
            font-size: 24px;
        }
        
        #enemy {
            width: 50px;
            height: 80px;
            background: red;
            position: absolute;
            border-radius: 10px;
            display: flex;
            justify-content: center;
            align-items: center;
            color: white;
            font-weight: bold;
            transition: all 0.1s;
        }
        
        @media (max-width: 400px) {
            .move-btn, .action-btn {
                padding: 15px;
                font-size: 18px;
            }
        }
    </style>
</head>
<body>
    <div id="game-container">
        <div id="stats">
            <div class="stat-item">
                <span class="stat-icon">❤️</span>
                <span id="health">100</span>
            </div>
            <div class="stat-item">
                <span class="stat-icon">🔫</span>
                <span id="ammo">30/30</span>
            </div>
            <div class="stat-item">
                <span class="stat-icon">⭐</span>
                <span id="score">0</span>
            </div>
        </div>
        
        <div id="game-canvas">
            <canvas id="canvas" width="400" height="300"></canvas>
            <div id="enemy" style="display: none;">💀</div>
        </div>
        
        <div id="aim-area">
            <span>[</span>
            <span id="crosshair">+</span>
            <span>]</span>
        </div>
        
        <div id="controls">
            <div id="movement-controls">
                <button class="move-btn" id="move-up">⬆️</button>
                <button class="move-btn" id="move-left">⬅️</button>
                <button class="move-btn" id="move-down">⬇️</button>
                <button class="move-btn" id="move-right">➡️</button>
                <button class="move-btn" id="move-up-left">↖️</button>
                <button class="move-btn" id="move-up-right">↗️</button>
                <button class="move-btn" id="move-down-left">↙️</button>
                <button class="move-btn" id="move-down-right">↘️</button>
            </div>
            
            <div id="action-controls">
                <button class="action-btn" id="shoot-btn">🔫 СТРЕЛЯТЬ</button>
                <button class="action-btn reload-btn" id="reload-btn">🔄 ПЕРЕЗАРЯДКА</button>
            </div>
        </div>
    </div>

    <script>
        // Игровые переменные
        let health = 100;
        let ammo = 30;
        let maxAmmo = 30;
        let score = 0;
        let gameActive = true;
        
        // Позиция врага
        let enemyX = 150;
        let enemyY = 100;
        let enemyActive = true;
        let enemyHealth = 100;
        
        // Позиция игрока (вид от первого лица)
        let playerX = 200;
        let playerY = 150;
        
        // Элементы интерфейса
        const healthSpan = document.getElementById('health');
        const ammoSpan = document.getElementById('ammo');
        const scoreSpan = document.getElementById('score');
        const enemyDiv = document.getElementById('enemy');
        const canvas = document.getElementById('canvas');
        const ctx = canvas.getContext('2d');
        
        // Обновление интерфейса
        function updateUI() {
            healthSpan.textContent = health;
            ammoSpan.textContent = ammo + '/' + maxAmmo;
            scoreSpan.textContent = score;
            
            // Меняем цвет здоровья
            if (health > 70) healthSpan.style.color = 'green';
            else if (health > 30) healthSpan.style.color = 'yellow';
            else healthSpan.style.color = 'red';
        }
        
        // Рисование 3D вида
        function draw3DView() {
            ctx.clearRect(0, 0, canvas.width, canvas.height);
            
            // Небо
            ctx.fillStyle = '#87CEEB';
            ctx.fillRect(0, 0, canvas.width, canvas.height/2);
            
            // Пол
            ctx.fillStyle = '#654321';
            ctx.fillRect(0, canvas.height/2, canvas.width, canvas.height/2);
            
            // Пол в перспективе
            ctx.fillStyle = '#8B4513';
            for (let i = 0; i < 10; i++) {
                let y = canvas.height/2 + i * 15;
                let width = canvas.width * (1 - i/15);
                let x = (canvas.width - width) / 2;
                ctx.fillRect(x, y, width, 5);
            }
            
            // Прицел
            ctx.strokeStyle = 'red';
            ctx.lineWidth = 2;
            ctx.beginPath();
            ctx.moveTo(canvas.width/2 - 20, canvas.height/2);
            ctx.lineTo(canvas.width/2 - 10, canvas.height/2);
            ctx.moveTo(canvas.width/2 + 10, canvas.height/2);
            ctx.lineTo(canvas.width/2 + 20, canvas.height/2);
            ctx.moveTo(canvas.width/2, canvas.height/2 - 20);
            ctx.lineTo(canvas.width/2, canvas.height/2 - 10);
            ctx.moveTo(canvas.width/2, canvas.height/2 + 10);
            ctx.lineTo(canvas.width/2, canvas.height/2 + 20);
            ctx.stroke();
            
            // Враг (если жив)
            if (enemyActive && enemyHealth > 0) {
                let enemyScreenX = canvas.width/2;
                let enemyScreenY = canvas.height/2 - 50;
                
                // Тело врага
                ctx.fillStyle = 'red';
                ctx.fillRect(enemyScreenX - 25, enemyScreenY - 40, 50, 80);
                
                // Глаза врага
                ctx.fillStyle = 'white';
                ctx.fillRect(enemyScreenX - 15, enemyScreenY - 25, 10, 10);
                ctx.fillRect(enemyScreenX + 5, enemyScreenY - 25, 10, 10);
                
                // Полоска здоровья врага
                ctx.fillStyle = 'green';
                ctx.fillRect(enemyScreenX - 30, enemyScreenY - 50, enemyHealth/2, 5);
                
                // Оружие врага
                ctx.fillStyle = 'gray';
                ctx.fillRect(enemyScreenX + 25, enemyScreenY - 20, 30, 10);
            }
        }
        
        // Выстрел
        function shoot() {
            if (!gameActive) return;
            
            if (ammo > 0) {
                ammo--;
                
                // Эффект выстрела
                ctx.fillStyle = 'yellow';
                ctx.beginPath();
                ctx.arc(canvas.width/2, canvas.height/2, 20, 0, Math.PI*2);
                ctx.fill();
                
                // Попадание во врага
                if (enemyActive && enemyHealth > 0) {
                    enemyHealth -= 50;
                    
                    if (enemyHealth <= 0) {
                        score += 100;
                        enemyActive = false;
                        enemyDiv.style.display = 'none';
                        
                        // Спавн нового врага через 2 секунды
                        setTimeout(() => {
                            enemyActive = true;
                            enemyHealth = 100;
                            enemyDiv.style.display = 'flex';
                        }, 2000);
                    }
                }
                
                updateUI();
                draw3DView();
            }
        }
        
        // Перезарядка
        function reload() {
            if (!gameActive) return;
            ammo = maxAmmo;
            updateUI();
        }
        
        // Движение игрока
        function move(direction) {
            if (!gameActive) return;
            
            // Проверка столкновения с врагом
            if (enemyActive) {
                health -= 1;
                updateUI();
                
                if (health <= 0) {
                    gameActive = false;
                    alert('ИГРА ОКОНЧЕНА! Счет: ' + score);
                    resetGame();
                }
            }
            
            draw3DView();
        }
        
        // Сброс игры
        function resetGame() {
            health = 100;
            ammo = 30;
            score = 0;
            gameActive = true;
            enemyActive = true;
            enemyHealth = 100;
            updateUI();
            draw3DView();
        }
        
        // Обработчики кнопок
        document.getElementById('shoot-btn').addEventListener('click', shoot);
        document.getElementById('reload-btn').addEventListener('click', reload);
        
        // Кнопки движения
        document.getElementById('move-up').addEventListener('click', () => move('up'));
        document.getElementById('move-down').addEventListener('click', () => move('down'));
        document.getElementById('move-left').addEventListener('click', () => move('left'));
        document.getElementById('move-right').addEventListener('click', () => move('right'));
        document.getElementById('move-up-left').addEventListener('click', () => move('up-left'));
        document.getElementById('move-up-right').addEventListener('click', () => move('up-right'));
        document.getElementById('move-down-left').addEventListener('click', () => move('down-left'));
        document.getElementById('move-down-right').addEventListener('click', () => move('down-right'));
        
        // Инициализация
        draw3DView();
        updateUI();
        
        // Автоматическая стрельба при тапе по экрану
        canvas.addEventListener('click', shoot);
        canvas.addEventListener('touchstart', (e) => {
            e.preventDefault();
            shoot();
        });
        
        // Предотвращаем скролл при нажатии на кнопки
        const buttons = document.querySelectorAll('button');
        buttons.forEach(button => {
            button.addEventListener('touchstart', (e) => e.preventDefault());
        });
    </script>
</body>
</html>
