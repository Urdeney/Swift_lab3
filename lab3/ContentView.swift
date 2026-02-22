
import SwiftUI




struct ContentView: View {
    
    
    var pf: PlayingField = PlayingField();
    
    
    var body: some View {
        VStack{
            TimelineView(.periodic(from: Date.now ,by: 1.0)){
                context in
                ScrollView{
                    VStack{
                        Text(self.pf.logger.content).lineLimit(nil).fixedSize(horizontal: false, vertical: true)
                        
                    }
                }
                Button(action: {self.pf.play()},
                       label: {
                    Text("Start Game")
                })
            }
            
        }
    }
}

//#Preview {
//    ContentView()
//}
