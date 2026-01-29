# Merbmaid - ASCII Mermaid Rendering for Ruby

Render flowchart, sequence, class, state, and entity relationship [Mermaid](https://mermaid.js.org/) notated diagrams as plain text (Unicode or ASCII) using Ruby. No browser, no network, and no dependencies needed.

*(BTW, Merbmaid is nothing to do with the classic Merb project. I just thought it was a cute reference, and that project's been dead for over a decade! :-))*

```ruby
require "merbmaid"

puts Merbmaid.render("graph LR
    A[Start] --> B{Decision}
    B -->|Yes| C[Do it]
    B -->|No| D[Skip it]")
```

```
┌───────┐     ┌──────────┐     ┌─────────┐
│       │     │          │     │         │
│ Start ├────►│ Decision ├─Yes►│  Do it  │
│       │     │          │     │         │
└───────┘     └─────┬────┘     └─────────┘
                    │
                    │
                    │
                   No
                    │
                    │          ┌─────────┐
                    │          │         │
                    └─────────►│ Skip it │
                               │         │
                               └─────────┘
```

## Install

```sh
gem install merbmaid
gem "merbmaid"
```

You know the score. Requires Ruby 3.4 or later.

## Usage

```ruby
require "merbmaid"

output = Merbmaid.render("graph LR; A --> B")
puts output
```

Options:

- `use_ascii` -- Use ASCII-only characters instead of Unicode box-drawing. Default `false`.
- `padding_x` -- Horizontal padding between nodes. Default `5`.
- `padding_y` -- Vertical padding between nodes. Default `5`.

Pass `use_ascii: true` for pure ASCII output (no Unicode box-drawing characters):

```ruby
output = Merbmaid.render("graph LR\n  A --> B", use_ascii: true)
```

```
+-------+     +----------+     +---------+
|       |     |          |     |         |
| Start |---->| Decision |-Yes>|  Do it  |
|       |     |          |     |         |
+-------+     +----------+     +---------+
                    |
                    |
                    |
                   No
                    |
                    |          +---------+
                    |          |         |
                    +--------->| Skip it |
                               |         |
                               +---------+
```

### CLI

Merbmaid also ships a command-line tool that reads Mermaid syntax from a file
or stdin and writes the rendered diagram to stdout.

```sh
merbmaid diagram.mmd
```

```sh
cat diagram.mmd | merbmaid
```

```sh
merbmaid --ascii diagram.mmd
```

## Supported diagrams

### Flowcharts

All four directions: `LR`, `RL`, `TD`/`TB`, `BT`. Subgraphs, node shapes
(rectangles, diamonds, rounded, etc.), edge labels, and dotted/thick edges.

```
graph TD
    A[Write Code] --> B[Run Tests]
    B --> C{Pass?}
    C -->|Yes| D[Ship It]
    C -->|No| A
```

```
┌────────────┐
│            │
│ Write Code │  ◄─┐
│            │    │
└──────┬─────┘    │
       │          │
       │          │
       │          │
       │          │
       ▼          │
┌────────────┐    │
│            │    │
│ Run Tests  │    │
│            │    │
└──────┬─────┘    │
       │          │
       │          │
       │          │
       │          │
       ▼          │
┌────────────┐    │
│            │    │
│   Pass?    │ No─┘
│            │
└──────┬─────┘
       │
       │
      Yes
       │
       ▼
┌────────────┐
│            │
│  Ship It   │
│            │
└────────────┘
```

### State diagrams

```
stateDiagram-v2
    [*] --> Idle
    Idle --> Running : start
    Running --> Idle : stop
```

### Sequence diagrams

```
sequenceDiagram
    Matz->>Dave: Hello Dave
    Dave-->>Matz: Hi Matz
    Matz->>Dave: How are you?
    Dave-->>Matz: Great!
```

```
┌──────┐          ┌──────┐
│ Matz │          │ Dave │
└───┬──┘          └───┬──┘
    │                 │
    │   Hello Dave    │
    │─────────────────▶
    │                 │
    │     Hi Matz     │
    ◀╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌│
    │                 │
    │  How are you?   │
    │─────────────────▶
    │                 │
    │     Great!      │
    ◀╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌│
    │                 │
┌───┴──┐          ┌───┴──┐
│ Matz │          │ Dave │
└──────┘          └──────┘
```

### Class diagrams

```
classDiagram
    class Animal {
        +String name
        +int age
        +makeSound()
    }
    class Dog {
        +String breed
        +fetch()
    }
    Animal <|-- Dog
```

```
┌───────────────┐
│ Animal        │
├───────────────┤
│ +name: String │
│ +age: int     │
├───────────────┤
│ +makeSound    │
└───────────────┘
        △
        └┐
         │
┌────────────────┐
│ Dog            │
├────────────────┤
│ +breed: String │
├────────────────┤
│ +fetch         │
└────────────────┘
```

### ER diagrams

```
erDiagram
    CUSTOMER ||--o{ ORDER : places
    ORDER ||--|{ LINE-ITEM : contains
```

```
┌──────────┐places┌───────┐
│ CUSTOMER │║───o╟│ ORDER │
└──────────┘      └───────┘
                      ║
      ───────────────── contains
      │               │
      ╟               │
┌───────────┐
│ LINE-ITEM │
└───────────┘
```

## How it works

Merbmaid parses the Mermaid text format, lays nodes out on a grid, routes
edges using A* pathfinding, and draws the result onto a 2D character canvas.
The whole thing is a pure-Ruby port of
[beautiful-mermaid](https://github.com/lukilabs/beautiful-mermaid) which is itself a TypeScript port of the Go-powered [mermaid-ascii](https://github.com/AlexanderGrooff/mermaid-ascii).

## Development

```sh
bundle install
bundle exec rake  # to test with Minitest
```

There are 110+ tests covering all five diagram types in both ASCII and
Unicode modes, using Minitest.

## License

MIT

## Credit

This project would not have been possible without:

* [beautiful-mermaid](https://github.com/lukilabs/beautiful-mermaid)
* [mermaid-ascii](https://github.com/AlexanderGrooff/mermaid-ascii)
* The original [Mermaid](https://mermaid.js.org/) itself
* Claude Code, which I drove to do the port!