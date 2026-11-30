import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["template", "items"]

  initialize() {
    this.nextIndex = Date.now()
  }

  add() {
    const item = this.templateTarget.content.cloneNode(true)
    const index = (this.nextIndex++).toString()

    for (const element of item.querySelectorAll("[name], [id], [for]")) {
      for (const attribute of ["name", "id", "for"]) {
        if (element.hasAttribute(attribute)) {
          element.setAttribute(attribute, element.getAttribute(attribute).replace("NEW_ITEM", index))
        }
      }
    }

    const title = item.querySelector("input[type=text]")
    this.itemsTarget.append(item)
    title.focus()
  }
}
