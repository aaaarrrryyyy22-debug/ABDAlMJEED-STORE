#include <orbis/libkernel.h>
#include <stdio.h>
#include <stdlib.h>

int main()
{
    setvbuf(stdout, NULL, _IONBF, 0);

    printf("ABDAlMJEED STORE\n");

    while (true)
    {
        sceKernelUsleep(1000000);
    }

    return 0;
}
