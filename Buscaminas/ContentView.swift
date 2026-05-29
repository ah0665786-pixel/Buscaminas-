import SwiftUI

struct ContentView: View {
    let filas = 9
    let columnas = 10
    let totalMinas = 10
    
    @State private var celdas = Array(repeating: Array(repeating: false, count: 10), count: 9)
    @State private var minas = Array(repeating: Array(repeating: false, count: 10), count: 9)
    @State private var gameOver = false
    @State private var victoria = false

    var body: some View {
        VStack(spacing: 20) {
            VStack {
                Text(gameOver ? "💥 ¡BOOM!" : (victoria ? "🏆 ¡GANASTE!" : "💣 Buscaminas"))
                    .font(.largeTitle.bold())
                    .foregroundColor(gameOver ? .red : (victoria ? .green : .primary))
            }

            // Tablero
            VStack(spacing: 4) {
                ForEach(0..<filas, id: \.self) { r in
                    HStack(spacing: 4) {
                        ForEach(0..<columnas, id: \.self) { c in
                            celdaView(r: r, c: c)
                        }
                    }
                }
            }
            .padding(10)
            .background(Color.secondary.opacity(0.1))
            .cornerRadius(12)

            Button(action: reiniciar) {
                Text("Reiniciar Juego")
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color.blue)
                    .cornerRadius(12)
            }
            .padding(.horizontal, 40)
        }
        .padding()
        .onAppear { reiniciar() }
    }

    // Vista de cada celda individual
    @ViewBuilder
    func celdaView(r: Int, c: Int) -> some View {
        Button(action: { tocar(r, c) }) {
            ZStack {
                if celdas[r][c] {
                    if minas[r][c] {
                        Rectangle().fill(Color.red.opacity(0.3))
                        Image(systemName: "flame.fill").foregroundColor(.red)
                    } else {
                        Rectangle().fill(Color.gray.opacity(0.2))
                        let n = contarMinasCerca(r: r, c: c)
                        if n > 0 {
                            Text("\(n)")
                                .fontWeight(.bold)
                                .foregroundColor(colorParaNumero(n))
                        }
                    }
                } else {
                    Rectangle()
                        .fill(LinearGradient(colors: [.green, .green.opacity(0.8)], startPoint: .topLeading, endPoint: .bottomTrailing))
                        .overlay(RoundedRectangle(cornerRadius: 4).stroke(Color.black.opacity(0.1), lineWidth: 1))
                }
            }
            .frame(width: 32, height: 32)
            .cornerRadius(4)
        }
        .disabled(celdas[r][c] || gameOver || victoria)
    }

    func tocar(_ r: Int, _ c: Int) {
        if minas[r][c] {
            revelarTodo()
            gameOver = true
        } else {
            revelarVacias(r: r, c: c)
            verificarVictoria()
        }
    }

    func revelarVacias(r: Int, c: Int) {
        // Algoritmo básico de expansión para celdas vacías
        guard r >= 0, r < filas, c >= 0, c < columnas, !celdas[r][c] else { return }
        
        celdas[r][c] = true
        
        // Si no tiene minas cerca, revela las vecinas (recursivo)
        if contarMinasCerca(r: r, c: c) == 0 {
            for dr in -1...1 {
                for dc in -1...1 {
                    revelarVacias(r: r + dr, c: c + dc)
                }
            }
        }
    }

    func contarMinasCerca(r: Int, c: Int) -> Int {
        var count = 0
        for dr in -1...1 {
            for dc in -1...1 {
                let nr = r + dr, nc = c + dc
                if nr >= 0, nr < filas, nc >= 0, nc < columnas, minas[nr][nc] {
                    count += 1
                }
            }
        }
        return count
    }

    func revelarTodo() {
        for r in 0..<filas {
            for c in 0..<columnas {
                celdas[r][c] = true
            }
        }
    }

    func verificarVictoria() {
        var reveladas = 0
        for r in 0..<filas {
            for c in 0..<columnas {
                if celdas[r][c] { reveladas += 1 }
            }
        }
        if reveladas == (filas * columnas) - totalMinas {
            victoria = true
        }
    }

    func reiniciar() {
        celdas = Array(repeating: Array(repeating: false, count: columnas), count: filas)
        minas = Array(repeating: Array(repeating: false, count: columnas), count: filas)
        gameOver = false
        victoria = false
        
        var colocadas = 0
        while colocadas < totalMinas {
            let r = Int.random(in: 0..<filas)
            let c = Int.random(in: 0..<columnas)
            if !minas[r][c] {
                minas[r][c] = true
                colocadas += 1
            }
        }
    }

    func colorParaNumero(_ n: Int) -> Color {
        switch n {
        case 1: return .blue
        case 2: return .green
        case 3: return .red
        case 4: return .purple
        default: return .orange
        }
    }
}

#Preview {
    ContentView()
}
