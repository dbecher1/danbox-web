
let Hooks = {}

Hooks.fadeOutHook = {
    mounted() {
        this.el.addEventListener('click', () => {
            this.el.classList.remove('opacity-100');
            this.el.classList.add('opacity-0');
            this.el.classList.add('pointer-events-none')
        });
    }
}

Hooks.preventFadeOut = {
    mounted() {
        this.el.addEventListener('click', e => {
            e.stopPropagation();
        })
    }
}

Hooks.fadeOutParentElement = {
    mounted() {
        this.el.addEventListener('click', () => {
            const parentId = this.el.dataset.parentId;
            const parent = document.getElementById(parentId);
            if (parent) parent.click();
        })
    }
}

export default Hooks;