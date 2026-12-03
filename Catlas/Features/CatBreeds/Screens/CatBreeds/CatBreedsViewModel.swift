import Observation

protocol CatBreedsViewModel: AnyObject, Observable {
    var state: CatBreedsViewState { get }

    func handle(event: CatBreedsViewEvent) async
}
