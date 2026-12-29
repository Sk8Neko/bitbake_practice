#include <stdio.h>
#include <unistd.h>

int main() {
    printf("Hello from Jetson Nano!\n");
    printf("Running on PID: %d\n", getpid());
    
    for (int i = 1; i <= 5; i++) {
        printf("Count: %d\n", i);
        sleep(1);
    }
    
    printf("Done!\n");
    return 0;
}
