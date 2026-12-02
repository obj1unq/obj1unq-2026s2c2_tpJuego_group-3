import wollok.game.*
import personaje.*
import direcciones.*
import slot-y-morral.*
import niveles.*
import configuraciones.*
import factory.*
import vidas-y-mate.*

object nivelManager {
    var property escenaActual = intro

    method escenaActual() = escenaActual

    method iniciarPantalla() {
        config.teclasIntro()
        game.addVisual(escenaActual)
    }

    method iniciarNivel() {
        jacinta.nivelActual(escenaActual)

        game.addVisual(escenaActual)

        escenaActual.activarNivel()

	    config.teclas()

        vidas.actualizar(jacinta.vida())

        const personaje = escenaActual.personaje()

        if (game.hasVisual(personaje)) {
            game.removeVisual(personaje)
        }

        escenaActual.agregarPersonaje()

        game.onCollideDo(jacinta, { objeto => objeto.chocar(jacinta)} )
    }

    method actualizarEscena() {
        escenaActual.validarFinal()
        escenaActual.pararMusica()
        game.clear()

        const nivelAnterior = escenaActual
        escenaActual = nivelAnterior.siguiente()
        
        escenaActual.iniciar()
    }

    method perder() {
        escenaActual.pararMusica()
        game.clear()
        gameOver.nivelAnterior(escenaActual)
        escenaActual = gameOver
        escenaActual.iniciar()
    }
}