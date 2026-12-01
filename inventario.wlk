import personaje.*
class Inventario {
    const numeroDeSlot
    const property position
    const personaje

    method image() {
        return "slot" + if(personaje.ingredientes().size() > numeroDeSlot){ 
            const ingrediente = personaje.ingredientes().get(numeroDeSlot)
            "-con-" + ingrediente.nombre() + ".png"
        } else {
            "-vacio.png"
        }
    }
}

object morral {
    const ingredientes = []    // lo hice como lista porque entiendo que puede tener repetidos

    method ingredientes() {
        return ingredientes
    }
    method agregarIngrediente(ingrediente) {
        ingredientes.add(ingrediente)
    }

    method tiene(ingrediente) {
        return ingredientes.contains(ingrediente)
    }

    method cantidadIngredientes() {
        return ingredientes.size()
    }

    method vaciarMorral() {
        ingredientes.forEach({ingrediente => self.perderIngrediente(ingrediente)})
    }
    method perderIngrediente(ingrediente) {
        ingredientes.remove(ingrediente)
    }
}