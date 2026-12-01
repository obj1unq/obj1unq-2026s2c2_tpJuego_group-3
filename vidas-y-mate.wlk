import wollok.game.*

class IconoVida {
    const property position

    method image() {
        return "vida.png"
    }

    method actualizar(debeMostrarse) {
        if (debeMostrarse and not game.hasVisual(self)) {
            game.addVisual(self)
        }
        if (not debeMostrarse and game.hasVisual(self)) {
            game.removeVisual(self)
        }
    }
}

object vidas {
    const vida1 = new IconoVida(position = game.at(1, 24))
    const vida2 = new IconoVida(position = game.at(2, 24))
    const vida3 = new IconoVida(position = game.at(3, 24))
        
    method actualizar(cantidad) {
        vida1.actualizar(cantidad >= 1)
        vida2.actualizar(cantidad >= 2)
        vida3.actualizar(cantidad >= 3)
    }
}

object mate {
    const property position = game.at(5, 24)
    
    var estado = cargado

    method image() {
        return estado.imagen()
    }

    method puedeUsarse() {
        return estado.sePuedeUsar()
    }

    method serTomadoPor(personaje) { //SE CAMBIO PARA POLIMORFISMO
        estado.serTomadoPor(self, personaje)

    }

    method recargar() {
        estado = cargado
    }

    method descargar() { //NUEVO METODO PARA POLIMORFISMO
        estado = descargado
        game.sound("audioTomarMate.mp3").play()
    }

    method serRecargadoEn(posicion, personaje) {  //SE CAMBIO PARA POLIMORFISMO
        if(lago.contiene(posicion)) {
            estado.recargar(self, personaje)
        } else {
            game.say( personaje, "Tengo que acercarme al lago para recargar el mate" )
            game.sound("audioNoSePuede.mp3").play()
        }
        
    }
}

object cargado {
    method imagen(){
        return "mate.png"
    }

    //method sePuedeUsar(){
    //    return true
    //} Con el polimorfismo no hace falta este metodo
    method serTomadoPor(unMate, personaje) { //NUEVO METODO PARA POLIMORFISMO
        personaje.recibirVidaExtra()
        unMate.descargar()
        game.say( personaje, "¡Qué rico el mate!" )
    }

    method recargar(mate, personaje) {
        game.say( personaje, "No necesito recargar el mate" )
        game.sound("audioNoSePuede.mp3").play()
    }
}

object descargado {
    method imagen(){
        return "mate-inactivo.png"
    }

    //method sePuedeUsar(){
    //    return false
    //} Con el polimorfismo no hace falta este metodo

    method serTomadoPor(unMate, personaje) { //NUEVO METODO PARA POLIMORFISMO
        game.sound("audioNoSePuede.mp3").play()
        self.error( "¡Se me terminó el mate che!" )
    }

    method recargar(mate, personaje) {
        mate.recargar()
        game.sound("audioRecargarMate.mp3").play()
        game.say( personaje, "¡Genial, recargué el mate!" )
    }
}

object lago {
    var activo = false

    method activar() {
        activo = true
    }

    method desactivar() {
        activo = false
    }

    method contiene(position) {        // la posicion donde esta jacinta, si esta dentro del lago y el lago esta activo, devuelve true
        return activo and 
               position.x().between(0, 1) and
               position.y().between(14, 19)
    }
}