//============================================================//
// prefer-arrow/prefer-arrow-functions, minus the functions an
// arrow function cannot replace.
//
// The upstream rule (eslint-plugin-prefer-arrow, last release:
// 2021) only spares functions that use `this`. An arrow
// function has no `arguments` binding either: rewriting such a
// function as an arrow changes what it does. The Google
// Analytics snippet `function gtag() { dataLayer.push(arguments) }`
// turns into a ReferenceError once written as an arrow inside
// an ES module, and gtag.js only reads a real `arguments`
// object, so rest parameters are no substitute.
//
// The rule still reports every other plain function: only the
// reports on functions that read their own `arguments` are
// dropped. The upstream package stays untouched.
//============================================================//
import preferArrowPlugin from "eslint-plugin-prefer-arrow"


const preferArrowRule = preferArrowPlugin.rules["prefer-arrow-functions"]

//============================================================//
// `arguments` read from a nested arrow function still belongs
// to the enclosing function: the scope manager resolves those
// references to its implicit `arguments` variable, while a
// nested plain function gets a variable of its own.
//============================================================//
const readsOwnArguments = (sourceCode, node) => {
  const argumentsVariable = sourceCode.getScope(node).set.get("arguments")
  return argumentsVariable !== undefined && argumentsVariable.references.length > 0
}

//============================================================//
// The upstream rule calls both `context.report(node, message)`
// and `context.report({node, ...})`.
//============================================================//
const reportedNode = (descriptor) => (descriptor.type === undefined ? descriptor.node : descriptor)

//============================================================//
// The rule context is frozen, so a Proxy cannot hand back
// another `report`: the wrapper context inherits from it and
// shadows `report` only.
//============================================================//
const withArgumentsSpared = (rule) => ({
  ...rule,
  create: (context) => rule.create(Object.create(context, {
    report: {
      value: (descriptor, ...rest) => {
        if (readsOwnArguments(context.sourceCode, reportedNode(descriptor))) return
        context.report(descriptor, ...rest)
      }
    }
  }))
})

export default {
  rules: {
    "prefer-arrow-functions": withArgumentsSpared(preferArrowRule)
  }
}
