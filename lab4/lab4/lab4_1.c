#include <stdio.h>
#include <stdlib.h>
#include <pthread.h>
#include <string.h>

// struct ThreadData ใว้สำหรับเก็บข้อมูล Thread ย่อย
typedef struct
{
    int *array;
    int size;
} ThreadData;

// function merge Arrary ที่เรียงแล้วเอามารวมกัน
void merge(int arr[], int left, int mid, int right)
{
    int i, j, k;
    int n1 = mid - left + 1; // หาขนาดของ Array ชั่วคราว
    int n2 = right - mid;

    // จองพื้นที่ให้ L , R
    int *L = (int *)malloc(n1 * sizeof(int));
    int *R = (int *)malloc(n2 * sizeof(int));

    // copy arr -> L and R
    for (i = 0; i < n1; i++)
        L[i] = arr[left + i];
    for (j = 0; j < n2; j++)
        R[j] = arr[mid + 1 + j];

    i = 0;
    j = 0;
    k = left;
    while (i < n1 && j < n2)
    {
        if (L[i] <= R[j])
        {
            arr[k] = L[i];
            i++;
        }
        else
        {
            arr[k] = R[j];
            j++;
        }
        k++;
    }

    while (i < n1)
    {
        arr[k] = L[i];
        i++;
        k++;
    }

    while (j < n2)
    {
        arr[k] = R[j];
        j++;
        k++;
    }
    free(L);
    free(R);
}

// function Merge Sort แบบ Recursive
void mergeSort(int arr[], int left, int right)
{
    if (left < right)
    {
        int mid = left + (right - left) / 2;
        mergeSort(arr, left, mid);
        mergeSort(arr, mid + 1, right);
        merge(arr, left, mid, right);
    }
}

// function sort จะเรียงข้อมูลใน Thread ของตัวเองจากที่แยกมา
void *thread_sort(void *arg)
{
    ThreadData *data = (ThreadData *)arg; // แปลงข้อมูลจาก void* เป็น ThreadData*
    mergeSort(data->array, 0, data->size - 1);
    return NULL;
}

int main()
{
    int numberList[] = {5, 1, 4, 6, 2, 3};
    int number_thread = 2;
    size_t lenNumberList = sizeof(numberList) / sizeof(numberList[0]);

    printf("Original array: ");
    for (int i = 0; i < lenNumberList; i++)
    {
        printf("%d ", numberList[i]);
    }
    printf("\n");

    pthread_t threads[number_thread];
    ThreadData threadData[number_thread];
    int sub_array_size = lenNumberList / number_thread;

    // ส่งข้อมูลไป Thread ย่อย และสร้าง Thread ย่อยของใครของมัน
    for (int i = 0; i < number_thread; i++)
    {
        threadData[i].array = &numberList[i * sub_array_size];
        threadData[i].size = sub_array_size;

        // ใน case ที่หารไม่ลงตัว เช่น มีข้อมูล 6 แต่มี 4 Thread
        if (i == number_thread - 1)
        {
            threadData[i].size += lenNumberList % number_thread;
        }

        pthread_create(&threads[i], NULL, thread_sort, &threadData[i]);
    }

    // รอ thread ทำงานเสร็จ
    for (int i = 0; i < number_thread; i++)
    {
        pthread_join(threads[i], NULL);
    }

    // รวมผลลัพธ์จากทุก Thread
    for (int i = 1; i < number_thread; i++)
    {
        merge(numberList, 0, (i * sub_array_size) - 1, ((i + 1) * sub_array_size) - 1);
    }

    printf("Sorted array: ");
    for (int i = 0; i < lenNumberList; i++)
    {
        printf("%d ", numberList[i]);
    }
    printf("\n");

    return 0;
}