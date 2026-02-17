/* Trigger class script
 *
 * Description: Trigger class script.
 * Version: 0.1
 * Author: Daniel Andrade
 *
 * This code may not be reused without proper permission from its creator.
 */

/**
 * Triggers are meant to handle events.
 * @param {String} name Trigger Name
 * @param {Object} [thisArg] object to use when calling handlers
 * @param {Boolean} [singleHandler] Flag that sets if a Trigger should take a single handler, optional, defaults to false
 */
function Trigger(name, thisArg, singleHandler){
    this.name = name;
    this.singleHandler = singleHandler ? true : false;
    this.handlers = new Array();
    this.length = 0;
    this.thisArg= typeof(thisArg) == typeof({}) ? thisArg : this;
}
/**
 * Add a handler to that trigger
 * @param {Function} handle Function to handle the evnt
 * @param {String} [key] A key, in case you want to delete afterwards or replace it
 * @returns {Boolean|Number} Returns it's index or false
 */
Trigger.prototype.AddHandler = function (handle, key){
    if (typeof handle == typeof function(){}){
        if (this.singleHandler){
            this.handlers = new Array();
        }
        var index = this.handlers.length;
        this.handlers.push(handle);
        if (typeof key == typeof "string"){
            if (this.handlers[key]){
                this.RemoveHandler(key);
            }
            this.handlers[key] = handle;
        }

        this.length = this.handlers.length;
        return index;
    }else{
        return false;
    }
}
/**
 * Removes a handler
 * @param {Function|String|Number} key The function itself, it's key or it's index
 * @returns {undefined}
 */
Trigger.prototype.RemoveHandler = function (key) {
    var index = 0;
    var indexString = 0;
    if (typeof key == typeof function(){}){
        index = this.handlers.indexOf(key);
    }else if (typeof key == typeof "string"){
        if (typeof this.handlers[key] == typeof function(){}){
            indexString = key;
            index = this.handlers.indexOf(this.handlers[key]);
        }
    }else if (typeof key == typeof 42){
        if (typeof this.handlers[key] == typeof function(){}){
            index = key;
        }
    }

    if (index > -1){
        if (!indexString){
            for (var i in this.handlers){
                if (this.handlers[i] == key && i != index){
                    indexString = i;
                }
            }
        }

        this.handlers[index] = null;
        if (indexString){
            this.handlers[indexString] = null;
        }
    }

    this.length = this.handlers.length;
}
/**
 * Triggers all the handlers associated
 * @returns {undefined}
 */
Trigger.prototype.Trigger = function(){
    for (var i = 0; i < this.handlers.length; i++){
        if (this.handlers[i]){
            this.handlers[i].apply(this.thisArg, arguments);
        }
    }
}