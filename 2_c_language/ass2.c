#include <stdio.h>

int main() {
    int a = 10;
    int b = 20;
    int sum = a + b;
    
    printf("Hello World!\n");
    printf("a = %d, b = %d\n", a, b);
    printf("Sum = %d\n", sum);
    
    if (sum > 25) {
        printf("Sum is greater than 25\n");
    } else {
        printf("Sum is less than or equal to 25\n");
    }
    
    return 0;
}
