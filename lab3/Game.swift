/*
 1 2 3
 4 5 6
 7 8 9
 */
class GameCell{
    var number: Int
    var symbol: SymbolType
    var value: Int
    
    
    init(_ number: Int, _ symbol: SymbolType,_ value: Int) {
        self.number = number
        self.symbol = symbol
        self.value = value
    }
}

enum SymbolType {case CROSS, ZERO, NONE
    func getShort() -> String {
        switch self {
        case .CROSS:
            return "x"
        case .ZERO:
            return "o"
        case .NONE:
            return "-"
        }
    }
}

protocol IObserver {
    var playerSymbol: SymbolType {get set}
    func Update(_ obj: IObservable) -> String;
}

protocol IObservable: AnyObject {
    var field : [GameCell] {get set}
    var listObserves : Dictionary<SymbolType, IObserver> {get set}
    var isGameFinished: Bool  {get set}
    var currentObserver: SymbolType {get set}
    
    func RegisterObserver(_ o: IObserver)
    func RemoveObserver(_ o: IObserver)
    func play()
    
    func getPlayingFieldPosition () -> String
}

protocol GameStatusCheckerDelegate {
    func CheckIsGameIsEnded(_ gameField: [GameCell], _ gameStatus: SymbolType, _ gameFlag: inout Bool, _ logger: ILogger)
}

class GameCellStatusChecker : GameStatusCheckerDelegate {
    func CheckIsGameIsEnded(_ gameField: [GameCell], _ gameStatus: SymbolType,_ gameFlag: inout Bool, _ logger: ILogger) {
        if (gameFlag == true){
            return
        }
        
        let gameFieldNumbers: [Int] = gameField.filter{$0.symbol == gameStatus}.map { $0.number }
        let numberSet = Set(gameFieldNumbers);
        let isGameWin =
        numberSet.isSuperset(of: Set([1,2,3])) ||
        numberSet.isSuperset(of: Set([4,5,6])) ||
        numberSet.isSuperset(of: Set([7,8,9])) ||
        numberSet.isSuperset(of: Set([1,4,7])) ||
        numberSet.isSuperset(of: Set([2,5,8])) ||
        numberSet.isSuperset(of: Set([3,6,9])) ||
        numberSet.isSuperset(of: Set([1,5,9])) ||
        numberSet.isSuperset(of: Set([3,5,7]))
        
        if (isGameWin == true) {
            gameFlag = isGameWin
            logger.log("Победил игрок \(gameStatus)")
            return
        }
        
        if (gameField.filter{$0.symbol == SymbolType.NONE}.isEmpty && gameFlag == false){
            gameFlag = true
            logger.log("Ничья")
            return
        }
    }
}


class PlayingField : IObservable {
    var field : [GameCell] = [
        GameCell(1,SymbolType.NONE,3),
        GameCell(2,SymbolType.NONE,2),
        GameCell(3,SymbolType.NONE,3),
        GameCell(4,SymbolType.NONE,2),
        GameCell(5,SymbolType.NONE,4),
        GameCell(6,SymbolType.NONE,2),
        GameCell(7,SymbolType.NONE,3),
        GameCell(8,SymbolType.NONE,2),
        GameCell(9,SymbolType.NONE,3)]
    var listObserves : Dictionary<SymbolType, IObserver> = [:]
    var isGameFinished: Bool = false
    var currentObserver: SymbolType = SymbolType.NONE
    var checkerDelegate: GameStatusCheckerDelegate = GameCellStatusChecker()
    var logger : ILogger = LogValueTextLogger(content: "")
    
    func RegisterObserver(_ o: any IObserver) {
        self.listObserves[o.playerSymbol] = o
    }
    
    func RemoveObserver(_ o: any IObserver) {
        self.listObserves.removeValue(forKey: o.playerSymbol)
    }
    
    func play() {
        //инициализация наблюдателей
        let playerCross = Player(SymbolType.CROSS, self)
        let playerZero = Player(SymbolType.ZERO, self)
        self.RegisterObserver(playerCross)
        self.RegisterObserver(playerZero)
        
        //ход игры
        while (isGameFinished == false) {
            for (key, val) in listObserves {
                if (isGameFinished == false) {
                    logger.log(val.Update(self))
                    currentObserver = key
                }
                checkerDelegate.CheckIsGameIsEnded(field, currentObserver, &isGameFinished, logger)
                
            }
        }
        logger.log(getPlayingFieldPosition())
    }
    
    
    func getPlayingFieldPosition () -> String {
        var output = ""
        for i in 0..<3 {
            for j in 0..<3 {
                let index = i * 3 + j
                output += self.field[index].symbol.getShort() + " "
            }
            output.append("\n")
        }
        return output
    }
    
    
}

class Player : IObserver {
    var playerSymbol: SymbolType
    
    init(_ playerType: SymbolType, _ playingField: IObservable){
        self.playerSymbol = playerType
        playingField.RegisterObserver(self)
    }
    
    func Update(_ obj: IObservable) -> String {
        let freeCells: [GameCell] = obj.field.filter{$0.symbol == SymbolType.NONE}
        let freeMax = freeCells.map{$0.value}.max()
        let selectedCell = freeCells.filter{$0.value == freeMax}.randomElement()
        selectedCell?.symbol = playerSymbol
        return "Ход игрока - \(playerSymbol.getShort()). Выбрана клетка \(selectedCell?.number, default: "None")"
    }
    
}

protocol ILogger
{
    var content: String {get set}
    func log(_ mes: String)
}

public class LogValueTextLogger: ILogger {
    var content: String
    
    init(content: String){
        self.content = content
    }
    func log(_ mes: String){
        self.content += "\n" + mes
    }
}
