package com.aura.asistente

import android.app.admin.DeviceAdminReceiver

/**
 * Administrador de dispositivo con una sola política: bloquear la pantalla
 * (force-lock). Es la alternativa para "bloquear pantalla" cuando el servicio
 * de accesibilidad no está activo.
 */
class AuraDeviceAdminReceiver : DeviceAdminReceiver()
