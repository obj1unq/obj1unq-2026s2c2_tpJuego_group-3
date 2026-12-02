import personaje.*

class Slot {
    const numeroDeSlot
    const property position
    const personaje

    method image() {
        return "slot" + if( personaje.inventario().size() > numeroDeSlot ){ 
            const ingrediente = personaje.inventario().get(numeroDeSlot)
            "-con-" + ingrediente.nombre() + ".png"
        } else {
            "-vacio.png"
        }
    }
}

object morral {
    const property ingredientes = [] 
    const capacidadMaxima = 3
    
    method agregarIngrediente(ingrediente) {
        self.validarAgregar()
        ingredientes.add(ingrediente)
    }

    method validarAgregar() {
        if( self.cantidadIngredientes() >= capacidadMaxima ) {
            game.sound( "audioNoSePuede.mp3" ).play()
            game.say( jacinta, "¡No puedo llevar más ingredientes!" )
            self.error("")
        }
    }

    method tiene(ingrediente) {
        return ingredientes.contains(ingrediente)
    }

    method cantidadIngredientes() {
        return ingredientes.size()
    }

    method vaciarMorral() {
        ingredientes.clear()
    }

    method removerIngrediente() {
        ingredientes.remove( ingredientes.first() )
    }

    method cargarIngredientes(unosIngredientes) {
        self.vaciarMorral()
        ingredientes.addAll(unosIngredientes)
    }
}