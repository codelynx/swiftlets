/// Result builder for constructing HTML element hierarchies
@resultBuilder
public struct HTMLBuilder {
    /// Preserve ordinary expressions, including a page's complete response.
    public static func buildExpression<Value>(_ value: Value) -> Value {
        value
    }

    /// Inline a component's body without introducing an extra HTML tag.
    public static func buildExpression<C: HTMLComponent>(_ component: C) -> C.Body where C.Body: HTMLElement {
        component.body
    }

    /// Keep an element's own tag and attributes when it also defines a body.
    public static func buildExpression<E: HTMLElement & HTMLComponent>(_ element: E) -> E where E.Body: HTMLElement {
        element
    }

    /// A response is a complete page body and cannot be mixed with HTML siblings.
    public static func buildBlock(_ response: ResponseBuilder) -> ResponseBuilder {
        response
    }

    /// Preserve the complete response selected by an if or switch.
    public static func buildEither(first: ResponseBuilder) -> ResponseBuilder {
        first
    }

    /// Preserve the alternative response, including its status and headers.
    public static func buildEither(second: ResponseBuilder) -> ResponseBuilder {
        second
    }

    // Empty block
    public static func buildBlock() -> EmptyHTML {
        EmptyHTML()
    }
    
    // Single element
    public static func buildBlock<E: HTMLElement>(_ element: E) -> E {
        element
    }
    
    // Multiple elements
    public static func buildBlock(_ elements: any HTMLElement...) -> HTMLGroup {
        HTMLGroup(elements: elements)
    }
    
    // Optional element
    public static func buildOptional(_ element: (any HTMLElement)?) -> AnyHTMLElement {
        guard let element else { return AnyHTMLElement(EmptyHTML()) }
        return AnyHTMLElement(element)
    }
    
    // If statement
    public static func buildIf<E: HTMLElement>(_ element: E?) -> AnyHTMLElement {
        buildOptional(element)
    }
    
    // Either branch (if)
    public static func buildEither<T: HTMLElement>(first: T) -> AnyHTMLElement {
        AnyHTMLElement(first)
    }
    
    // Either branch (else)
    public static func buildEither<F: HTMLElement>(second: F) -> AnyHTMLElement {
        AnyHTMLElement(second)
    }
    
    // Array of elements
    public static func buildArray<E: HTMLElement>(_ elements: [E]) -> HTMLGroup {
        HTMLGroup(elements: elements)
    }
    
    // Limited availability (if #available)
    public static func buildLimitedAvailability<E: HTMLElement>(_ element: E) -> E {
        element
    }
}
