import wollok.game.*
import personaje.*
import factory.*
import obstaculos.*
import enemigos.*
import vidas-y-mate.*
import nivelManager.*
import configuraciones.*
import colision-y-clases.*
import mapas.*

class Nivel inherits Visual {
    var property personaje = jacinta
    var property position = game.origin()
    const musica = game.sound( "audioNivel1y2.mp3" )

    method activarNivel() {
        musicaPantallas.detener("")
        game.addVisual( self.meta() )
        game.addVisual( new CartelControles( image = self.imagenControles() ) )
        musica.play()
    }

    method image()

    method validarFinal() {}

    method siguiente() {
        self.validarFinal()
        return self.siguienteNivel()
    }

    method siguienteNivel()

    method meta()

    method agregarPersonaje() {
        self.prepararPersonaje()
        game.addVisual(personaje)
    }

    method buscarEn(posicion) { } // para el uso de la tecla b

    method usarFacon() { } // para el uso de tecla f

    method recargarMate() { } // para el uso de tecla r

    method iniciar() {
        nivelManager.iniciarNivel()
    }

    method pararMusica() {
        musica.stop()
    }

    method prepararPersonaje() {
        if(personaje.perdio()) {
            personaje.reiniciarSalud()
        }
    }

    method imagenControles() 

    method mapa()  

    method puedePisarse(posicion) {
        return self.mapa().puedePisarse(posicion)
    }
}

object nivel1 inherits Nivel { // pastizal
    override method activarNivel() {
	    factoryArbustos.crear()
        game.addVisual(mate)
        config.slot()
        super()
    }

    override method image() {
        return "fondoNivel1.jpg"
    }

    override method validarFinal(){
        if( personaje.cantidadIngredientes() < 3 ) {
            game.say( personaje,  "Me faltan ingredientes" ) // personaje.error("Me faltan ingredientes")
            self.error("")
        }
    }

    override method meta() {
        return metaNivel1
    }

    override method agregarPersonaje() {
        personaje.position( game.origin() ) 
        super()
    }

    override method buscarEn(posicion) { // tecla b 
        personaje.buscarEn(posicion)
    }

    override method prepararPersonaje() {
        personaje.reiniciarEstado()
    }

    override method imagenControles() = "controlesNivel1.png"

    override method mapa(){
        return mapaNivel1
    }

    override method siguienteNivel() {
        return introNivel2
    }
}

object nivel2 inherits Nivel { // campo con caminos
    override method activarNivel() {
        lago.desactivar()
        game.addVisual(mate)
        self.reiniciarEnemigos()
        self.persecuciónAPersonaje()
        config.slot()
        super() 
        lago.activar()
    }

    method reiniciarEnemigos() {
        pampero.position( game.at(15,15) )
        lobizón.position( game.at(20, 20) )

        game.addVisual(pampero)
        game.addVisual(lobizón)
    }

    method persecuciónAPersonaje() {
        game.onTick( 1000, "movimientoPampero", { pampero.perseguirAPersonaje() } )
        game.onTick( 1600, "movimientoLobizon", { lobizón.perseguirAPersonaje() } )
    }

    override method image() {
        return "fondoNivel2.jpeg"
    }

    override method validarFinal(){
        if( game.hasVisual(lobizón) ){ 
            game.say( personaje, "Tengo que ahuyentar al lobizón" )
            self.error("")
        }
    }

    override method meta() {
        return metaNivel2
    }

    override method agregarPersonaje() {
        personaje.position( game.at(2, 21) ) 
        super()
    }

    override method prepararPersonaje() {
        if( personaje.perdio() ) {
            super()
            personaje.restaurarEstado()
        }
    }

    override method usarFacon() { // tecla f
        personaje.usarFacon()
    }

    override method recargarMate() { // tecla r
        personaje.recargarMate()
    }
    override method imagenControles() = "controlesNivel2.png"

    override method mapa(){
        return mapaNivel2
    }

    override method siguienteNivel() {
      return introNivel3
    }
}

object nivel3 inherits Nivel( musica = game.sound( "audioNivel3.mp3" ) ) { // peña
    var ingredientesInicio = []

    override method activarNivel() {
        config.slot()
        game.addVisual(mate)
        super()
        self.parejas()
    }

    method parejas() {
      const pareja1 = new ParejaDeBaile ( imagen = "pareja1.gif", posicionX = 5, tipoProyectil = #{constructorAlpargata, constructorSombrero, constructorPañuelo} )
      const pareja2 = new ParejaDeBaile ( imagen = "pareja2.gif", posicionX = 20, tipoProyectil = #{constructorAlpargata, constructorSombrero, constructorPañuelo} )

      game.addVisual(pareja1)
      game.addVisual(pareja2)

      game.onTick( 3000, "lanzamientoProyectilesPareja1", { pareja1.lanzarProyectil() } )
      game.onTick( 3000, "lanzamientoProyectilesPareja2", { pareja2.lanzarProyectil() } )
    }

    override method image() { 
        return "fondoNivel3.png"
    }

    override method meta() {
        return metaNivel3
    }

    override method agregarPersonaje() {
        personaje.position( game.at(12, 1) ) 
        personaje.restaurarEstado()
        super()
    }

    override method prepararPersonaje() {
        if( personaje.perdio() ) {
            super()
            personaje.cargarIngredientes(ingredientesInicio)
        } else {
            ingredientesInicio = personaje.inventario().copy()
        }
    }

    override method usarFacon() { // tecla f
        personaje.usarFacon()
    }

    override method imagenControles() = "controlesNivel3.png"

    override method mapa(){
        return mapaNivel3
    }

    override method siguienteNivel() {
      return finDelJuego
    }
}

class Meta inherits Colisionable{
    var property position = game.at(23, 7)
    
    method image() = "meta.png" 
    override method interactuarCon(personaje) { 
        nivelManager.actualizarEscena()
    } 
}
object metaNivel1 inherits Meta {
}

object metaNivel2 inherits Meta {
    override method position() = game.at(23, 7)
}

object metaNivel3 inherits Meta {
    override method position() = game.at(13, 21)
    override method image() = "meta2.png"

    override method interactuarCon(personaje) { 
        personaje.dejarIngrediente()
        if( personaje.cantidadIngredientes() <= 1 ) {
            super(personaje)
        }
    }
}

class Pantalla {
    method image()

    method position() = game.origin()

    method siguiente()

    method iniciar() {
        musicaPantallas.iniciar( self.nombreMusica() )
        nivelManager.iniciarPantalla()
    } 
    method validarFinal() {}

    method pararMusica() {}

    method nombreMusica() = "audioIntro.mp3"

    method puedePisarse(position) = true 
}

object intro inherits Pantalla {
    override method image() = "introJuego.png"
    override method siguiente() = introControles
}

object introControles inherits Pantalla {
    override method image() = "introControles.png"
    override method siguiente() = introNivel1
}

object introNivel1 inherits Pantalla {
    override method image() = "introNivel1.png"
    override method siguiente() = nivel1
}

object introNivel2 inherits Pantalla {
    override method image() = "introNivel2.png"
    override method siguiente() = nivel2
}

object introNivel3 inherits Pantalla {
    override method image() = "introNivel3.png"
    override method siguiente() = nivel3
}

object gameOver inherits Pantalla {
    var property nivelAnterior = nivel1

    override method image() = "gameOver.png"
    override method siguiente() = nivelAnterior
    override method nombreMusica() = "audioGameOver.mp3"
}
object finDelJuego inherits Pantalla {
    override method image() = "gameWin.png"
    override method siguiente() = creditos
    override method nombreMusica() = "audioWin.mp3"
}

object creditos inherits Pantalla {
    override method image() = "creditos.png"
    override method siguiente() = nivel1
    override method nombreMusica() = "audioWin.mp3"
}

class CartelControles {
    const property image
    method position() = game.at(20, 24)
}

object musicaPantallas {
    var musica = null
    var nombreMusica = ""
    var sonando = false

    method iniciar(_nombreMusica) {
        if ( not sonando or nombreMusica != _nombreMusica ) {
            self.detener(_nombreMusica)
            nombreMusica = _nombreMusica
            musica = game.sound(nombreMusica)
            musica.shouldLoop(true)
            musica.play()
            sonando = true
        }
    }

    method detener(_nombreMusica) {
        if ( sonando and nombreMusica != _nombreMusica ) {
            musica.stop()
            sonando = false
            nombreMusica = ""
        }
    }
}