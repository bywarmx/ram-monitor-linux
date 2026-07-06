# RAM Monitor & Auto-Cleanup for Linux

Un monitor ligero y automático de memoria RAM diseñado para sistemas Linux. Cuando el uso de la memoria RAM alcanza o supera el **95%** (umbral personalizable), el monitor libera memoria automáticamente limpiando de forma segura las cachés del sistema (`drop_caches`) y compactando la memoria fragmentada (`compact_memory`). Esto previene que el sistema se sature y que la computadora se congele (freeze).

---

## 🚀 Características
* **Monitoreo en tiempo real:** Comprueba el estado de la memoria RAM cada 5 segundos (configurable).
* **Limpieza inteligente:** 
  1. Ejecuta un `sync` para asegurar la escritura segura del búfer al disco.
  2. Libera caché de página, dentries e inodes (`echo 3 > /proc/sys/vm/drop_caches`).
  3. Compacta la memoria para optimizar la paginación (`echo 1 > /proc/sys/vm/compact_memory`).
* **Registro de eventos detallado:** Registra la hora exacta de la liberación, el porcentaje previo/posterior de RAM y los **5 procesos que más RAM consumían** antes del limpiado en `/var/log/ram_monitor.log`.
* **Servicio Systemd integrado:** Corre silenciosamente en segundo plano como un servicio del sistema y se inicia automáticamente con el sistema operativo.

---

## 🛠️ Métodos de Instalación

Puedes instalar este monitor de RAM usando cualquiera de las siguientes tres maneras rápidas:

### Método 1: Por `curl` (Instalación rápida en una línea)
Descarga y ejecuta directamente el instalador desde el repositorio:
```bash
curl -fsSL https://raw.githubusercontent.com/bywarmx/ram-monitor-linux/main/install_ram_monitor.sh | sudo bash
```

### Método 2: Por `wget` (Alternativa rápida)
Si no tienes `curl`, puedes usar `wget` para ejecutar el instalador directamente:
```bash
wget -qO- https://raw.githubusercontent.com/bywarmx/ram-monitor-linux/main/install_ram_monitor.sh | sudo bash
```

### Método 3: Por `git` (Clonando el repositorio)
Si prefieres tener una copia local del código fuente y probarlo o modificarlo:
1. Clona el repositorio e ingresa a la carpeta:
   ```bash
   git clone https://github.com/bywarmx/ram-monitor-linux.git
   cd ram-monitor-linux
   ```
2. Concede permisos de ejecución al instalador y ejecútalo:
   ```bash
   chmod +x install_ram_monitor.sh
   sudo ./install_ram_monitor.sh
   ```

---

## 📊 Gestión y Monitoreo

Una vez instalado, el monitor se ejecuta en segundo plano. Puedes controlarlo mediante `systemctl`:

* **Comprobar si el servicio está activo:**
  ```bash
  sudo systemctl status ram_monitor.service
  ```
* **Ver los registros (logs) de limpieza en tiempo real:**
  ```bash
  tail -f /var/log/ram_monitor.log
  ```
* **Detener el monitoreo:**
  ```bash
  sudo systemctl stop ram_monitor.service
  ```
* **Iniciar el monitoreo:**
  ```bash
  sudo systemctl start ram_monitor.service
  ```
* **Reiniciar el servicio:**
  ```bash
  sudo systemctl restart ram_monitor.service
  ```

---

## ⚙️ Personalización

Si deseas cambiar el umbral de limpieza (ej. a 90%) o el intervalo de tiempo:
1. Abre el archivo de configuración instalado:
   ```bash
   sudo nano /usr/local/bin/ram_monitor.sh
   ```
2. Modifica las variables al principio del archivo:
   ```bash
   THRESHOLD=95         # Umbral en porcentaje para la liberación
   CHECK_INTERVAL=5     # Segundos entre cada comprobación
   ```
3. Guarda los cambios (`Ctrl+O`, `Enter`, `Ctrl+X`) y reinicia el servicio para aplicar los cambios:
   ```bash
   sudo systemctl restart ram_monitor.service
   ```

---

## ❌ Desinstalación

Para eliminar completamente el monitor de tu sistema, ejecuta los siguientes comandos:

```bash
# 1. Detener y deshabilitar el servicio
sudo systemctl stop ram_monitor.service
sudo systemctl disable ram_monitor.service

# 2. Eliminar los archivos del sistema
sudo rm /etc/systemd/system/ram_monitor.service
sudo rm /usr/local/bin/ram_monitor.sh

# 3. Recargar el demonio de systemd y eliminar los logs (opcional)
sudo systemctl daemon-reload
sudo rm /var/log/ram_monitor.log

echo "RAM Monitor desinstalado correctamente."
```
