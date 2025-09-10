#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>
#include <sys/wait.h>
#include <string.h>

struct SalesRecord
{
  int orderId;
  char date[11];
  char region[6];
  char product[100];
  double amount;
  char month[10];
  struct SalesRecord *next;
};

struct SalesRecord *readSalesData(const char *filepath)
{
  FILE *fp = fopen(filepath, "r");

  if (fp == NULL)
  {
    printf("Error: Cannot open file! %s \n", filepath);
  }

  struct SalesRecord *head = NULL;
  struct SalesRecord *tail = NULL;
  char line[256];

  fgets(line, sizeof(line), fp);

  while (fgets(line, sizeof(line), fp) != NULL)
  {
    struct SalesRecord *newNode = (struct SalesRecord *)malloc(sizeof(struct SalesRecord));
    if (newNode == NULL)
    {
      printf("Error: Memory allocation failed.\n");
      break;
    }

    char *token;
    token = strtok(line, ",");
    newNode->orderId = atoi(token);

    token = strtok(NULL, ",");
    strcpy(newNode->date, token);

    token = strtok(NULL, ",");
    strcpy(newNode->region, token);

    token = strtok(NULL, ",");
    strcpy(newNode->product, token);

    token = strtok(NULL, ",");
    newNode->amount = atof(token);

    newNode->next = NULL;

    if (head == NULL)
    {
      head = newNode;
      tail = newNode;
    }
    else
    {
      tail->next = newNode;
      tail = newNode;
    }
  }

  fclose(fp);
  return head;
}

void printSalesData(struct SalesRecord *head)
{
  struct SalesRecord *current = head;
  while (current != NULL)
  {
    printf("Order ID: %d, Date: %s, Region: %s, Product: %s, Amount: %.2f\n",
           current->orderId, current->date, current->region, current->product, current->amount);
    current = current->next;
  }
}

void freeMemory(struct SalesRecord *head)
{
  struct SalesRecord *temp;
  while (head != NULL)
  {
    temp = head;
    head = head->next;
    free(temp);
  }
}

void findTotalAmount(struct SalesRecord *head)
{
  pid_t pid = fork();

  if (pid < 0)
  {
    perror("Folk Failed");
    exit(1);
  }
  else if (pid == 0)
  {
    char regionInput[20];
    double totalAmount = 0.0;
    struct SalesRecord *current = head;

    printf("Process ID %d: Please input region: ", getpid());
    scanf("%19s", regionInput);

    while (current != NULL)
    {
      if (strcmp(current->region, regionInput) == 0)
      {
        totalAmount += current->amount;
      }
      current = current->next;
    }
    printf("Process ID %d: The total amount of region %s from january to march is %.0f\n", getpid(), regionInput, totalAmount);
    exit(1);
  }
  else
  {
    printf("Process ID %d: Please wait....\n", getpid());
    waitpid(pid, NULL, 0);
  }
}

// ข้อที่ 1
void findTotalAmount_all(struct SalesRecord *head_jan, struct SalesRecord *head_feb, struct SalesRecord *head_mar)
{
  pid_t pid = fork();

  if (pid < 0)
  {
    perror("Folk Failed");
    exit(1);
  }
  else if (pid == 0)
  {
    char regionInput[20];
    double totalAmount = 0.0;
    struct SalesRecord *current_jan = head_jan;
    struct SalesRecord *current_feb = head_feb;
    struct SalesRecord *current_mar = head_mar;

    printf("Process ID %d: Please input region: ", getpid());
    scanf("%19s", regionInput);

    while (current_jan != NULL)
    {
      if (strcmp(current_jan->region, regionInput) == 0)
      {
        totalAmount += current_jan->amount;
      }
      current_jan = current_jan->next;
    }

    while (current_feb != NULL)
    {
      if (strcmp(current_feb->region, regionInput) == 0)
      {
        totalAmount += current_feb->amount;
      }
      current_feb = current_feb->next;
    }

    while (current_mar != NULL)
    {
      if (strcmp(current_mar->region, regionInput) == 0)
      {
        totalAmount += current_mar->amount;
      }
      current_mar = current_mar->next;
    }
    printf("Process ID %d: The total amount of region %s from january to march is %.0f\n", getpid(), regionInput, totalAmount);
    exit(1);
  }
  else
  {
    printf("Process ID %d: Please wait....\n", getpid());
    waitpid(pid, NULL, 0);
  }
}

// ข้อที่ 2
void findTotalamount_product(struct SalesRecord *head_jan, struct SalesRecord *head_feb, struct SalesRecord *head_mar)
{
  pid_t pid = fork();

  if (pid < 0)
  {
    perror("Folk Failed");
    exit(1);
  }
  else if (pid == 0)
  {
    char productInput[100];
    double totalAmount = 0.0;
    struct SalesRecord *current_jan = head_jan;
    struct SalesRecord *current_feb = head_feb;
    struct SalesRecord *current_mar = head_mar;

    printf("Process ID %d: Please input product name: ", getpid());
    fgets(productInput, sizeof(productInput), stdin);
    productInput[strcspn(productInput, "\n")] = 0;

    while (current_jan != NULL)
    {
      if (strcmp(current_jan->product, productInput) == 0)
      {
        totalAmount += current_jan->amount;
      }
      current_jan = current_jan->next;
    }

    while (current_feb != NULL)
    {
      if (strcmp(current_feb->product, productInput) == 0)
      {
        totalAmount += current_feb->amount;
      }
      current_feb = current_feb->next;
    }

    while (current_mar != NULL)
    {
      if (strcmp(current_mar->product, productInput) == 0)
      {
        totalAmount += current_mar->amount;
      }
      current_mar = current_mar->next;
    }

    printf("Process ID %d: The total amount of %s from january to march is %.0f\n", getpid(), productInput, totalAmount);
    exit(1);
  }
  else
  {
    printf("Process ID %d: Please wait....\n", getpid());
    waitpid(pid, NULL, 0);
  }
}

// ข้อที่ 3
void findSalesRecordByOrderId(struct SalesRecord *head_jan, struct SalesRecord *head_feb, struct SalesRecord *head_mar)
{
  pid_t pid = fork();

  if (pid < 0)
  {
    perror("Folk Failed");
    exit(1);
  }
  else if (pid == 0)
  {
    int orderID = 0;
    double totalAmount = 0.0;
    struct SalesRecord *current_jan = head_jan;
    struct SalesRecord *current_feb = head_feb;
    struct SalesRecord *current_mar = head_mar;

    printf("Process ID %d: Please input OrderID: ", getpid());
    scanf("%d", &orderID);

    while (current_jan != NULL)
    {
      if (current_jan->orderId == orderID)
      {
        printf("Process ID %d: Found in sales_january.csv \n", getpid());
        printf("Process ID %d:    OrderID = %d, \n", getpid(), current_jan->orderId);
        printf("Process ID %d:    Date = %s, \n", getpid(), current_jan->date);
        printf("Process ID %d:    Region = %s, \n", getpid(), current_jan->region);
        printf("Process ID %d:    Product = %s, \n", getpid(), current_jan->product);
        printf("Process ID %d:    Amount = %.2f, \n", getpid(), current_jan->amount);
      }
      current_jan = current_jan->next;
    }

    while (current_feb != NULL)
    {
      if (current_feb->orderId == orderID)
      {
        printf("Process ID %d: Found in sales_february.csv \n", getpid());
        printf("Process ID %d:    OrderID = %d, \n", getpid(), current_feb->orderId);
        printf("Process ID %d:    Date = %s, \n", getpid(), current_feb->date);
        printf("Process ID %d:    Region = %s, \n", getpid(), current_feb->region);
        printf("Process ID %d:    Product = %s, \n", getpid(), current_feb->product);
        printf("Process ID %d:    Amount = %.2f, \n", getpid(), current_feb->amount);
      }
      current_feb = current_feb->next;
    }

    while (current_mar != NULL)
    {
      if (current_mar->orderId == orderID)
      {
        printf("Process ID %d: Found in sales_march.csv \n", getpid());
        printf("Process ID %d:    OrderID = %d, \n", getpid(), current_mar->orderId);
        printf("Process ID %d:    Date = %s, \n", getpid(), current_mar->date);
        printf("Process ID %d:    Region = %s, \n", getpid(), current_mar->region);
        printf("Process ID %d:    Product = %s, \n", getpid(), current_mar->product);
        printf("Process ID %d:    Amount = %.2f, \n", getpid(), current_mar->amount);
      }
      current_mar = current_mar->next;
    }
    exit(1);
  }
  else
  {
    printf("Process ID %d: Please wait....\n", getpid());
    waitpid(pid, NULL, 0);
  }
}

int main()
{
  struct SalesRecord *sales_jan = readSalesData("/home/iu/arismonx/cos3105/lab3/file/sales_january.csv");
  struct SalesRecord *sales_feb = readSalesData("/home/iu/arismonx/cos3105/lab3/file/sales_february.csv");
  struct SalesRecord *sales_mar = readSalesData("/home/iu/arismonx/cos3105/lab3/file/sales_march.csv");

  printf("-----[january]-----\n");
  printSalesData(sales_jan);
  printf("-----[february]-----\n");
  printSalesData(sales_feb);
  printf("-----[march]-----\n");
  printSalesData(sales_mar);

  // ข้อที่ 1
  findTotalAmount_all(sales_jan, sales_feb, sales_mar);

  // ข้อที่ 2
  findTotalamount_product(sales_jan, sales_feb, sales_mar);

  // ข้อที่ 3
  findSalesRecordByOrderId(sales_jan, sales_feb, sales_mar);

  freeMemory(sales_jan);
  freeMemory(sales_feb);
  freeMemory(sales_mar);

  return 0;
}