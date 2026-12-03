import colision-y-clases.*
import wollok.game.*
import direcciones.*
import slot-y-morral.*
import vidas-y-mate.*
import nivelManager.*

object jacinta inherits Visual {
  var property nivelActual = nivelManager.escenaActual()

  var property position = game.origin()

  const inventario = morral 

  var vida = 3

  var últimaDirección = abajo

  var estadoMovimiento = normal

  var tieneFacon = false 

  method estadoMovimiento() = estadoMovimiento

  method vida() {
    return vida
  }

  method tieneFacon() {
    return tieneFacon
  }

  method image() { 
    return últimaDirección.imagenPersonaje( tieneFacon )
  }

  method mover(dirección) {
    últimaDirección = dirección
    if ( not self.perdio() ) {             
      game.sound( "audioPaso.mp3" ).play()
      position = estadoMovimiento.moverseHacia( dirección, self ) 
    } 
  }

  method inventario() = inventario.ingredientes()

  method cantidadIngredientes() = inventario.cantidadIngredientes()

  method agregarIngrediente(ingrediente) {
    inventario.agregarIngrediente(ingrediente)
  }

  method dejarIngrediente() {
    inventario.removerIngrediente()
  }

  method cargarIngredientes(ingredientes) {
    inventario.cargarIngredientes(ingredientes)
  }

  method recibirDanio() {
    vida = ( vida - 1 ).max(0)
    vidas.actualizar(vida)

    if ( self.perdio() ) {
      nivelManager.perder()
    }
  }

  method perdio() {
    return vida <= 0
  }

  // MATE - VIDA
  method recibirVidaExtra() {       
    self.validarCantidadVidas()  
    vida = ( vida + 1 ).min(3)
    vidas.actualizar(vida)
  }

  method tomarMate() { 
    if ( not self.perdio() ) {
      self.validarCantidadVidas()
      mate.serTomadoPor(self)
    }
  }

  method validarCantidadVidas() {  
    if ( vida >= 3 ) {
      game.sound( "audioNoSePuede.mp3" ).play()
      self.error( "No necesito tomar mate" )
    }
  }

  method intentarRecargarMate() {  
    if ( not self.perdio() ) {
      nivelActual.recargarMate()
    }
  }

  method recargarMate() {
    mate.serRecargadoEn(position, self)
  }

  method estáEnElLago() {
    return lago.contiene(position)
  }

  method reiniciarEstado() {
    self.reiniciarSalud()
    inventario.vaciarMorral()
  }

  method reiniciarSalud(){
    vida = 3
    vidas.actualizar(vida)
    mate.recargar()
  }

  // NIVEL 1 - ARBUSTOS
  method intentarBuscarEn(posicion) {
    if ( not self.perdio() ) {
      nivelActual.buscarEn(posicion)
    }
  }

  method buscarEn(posicion) {
    self.validarBuscarEn(posicion)
    self.inspeccionarEn(posicion)
  }

  method validarBuscarEn(posicion) {
    if ( not self.hayArbustoEn(posicion) ){
      self.error( "No hay nada acá" )
    }
  }

  method hayArbustoEn(posicion) {
    return not self.arbustosEn(posicion).isEmpty() 
  }

  method arbustoEn(posicion) {
    return self.arbustosEn(posicion).anyOne()
  }

  method arbustosEn(posicion) {
    return game.getObjectsIn(posicion).filter( { elemento => self.esArbustoVálidoParaBuscar(elemento) } )
  }

  method esArbustoVálidoParaBuscar(elemento) {
    return elemento != self and elemento.esUnArbusto() 
  }
  
  method inspeccionarEn(posicion) {
    const arbusto = self.arbustoEn(posicion)
    arbusto.serInspeccionadoPor(self)
  }

  method serEmpujada(){
    const posiciónHaciaAtras = últimaDirección.opuesta().siguiente(position)
    position = posiciónHaciaAtras
  }

  // NIVEL 2 - PAMPERO
  method marearse() {
    estadoMovimiento = mareada
    game.schedule( 8000, { self.volverALaNormalidad() } )
  }

  method volverALaNormalidad() {
    estadoMovimiento = normal
    game.say( self, "Se me pasó el mareo" )
  }

  // NIVEL 2 - LOBIZON
  method intentarUsarFacon() {
    if ( not self.perdio() ) {
      nivelActual.usarFacon()
    }
  }

  method usarFacon() {
    tieneFacon = true
    game.sound( "audioFacon.mp3" ).play()
    game.say( self, "Tomá" )
    self.guardarFacon()
  }

  method guardarFacon() {
    game.schedule( 1000, { tieneFacon = false } )
  }

  // PARA NIVEL 3
  method restaurarEstado() {
    estadoMovimiento = normal
    tieneFacon = false
  }
}

// ESTADOS DE MOVIMIENTO JACINTA
object mareada {
  method moverseHacia(dirección, personaje) {
    return dirección.opuesta().siguiente( personaje.position() )
  }
}

object normal {
  method moverseHacia(dirección, personaje) {
    return dirección.siguiente( personaje.position() )
  }
} 