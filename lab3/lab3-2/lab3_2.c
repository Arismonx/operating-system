#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include <sys/wait.h>
#include <ctype.h>
#include <stdbool.h>

struct preposition
{
    char word[100];
    int count;
    struct preposition *next;
};

// creata Node
struct preposition *createNode(const char *str)
{
    struct preposition *newNode = (struct preposition *)malloc(sizeof(struct preposition));
    if (newNode == NULL)
    {
        perror("Error: Memory allocation failed");
        exit(1);
    }
    strcpy(newNode->word, str);
    newNode->count = 0;
    newNode->next = NULL;
    return newNode;
}

// read file from pathfile to store linkedlist
struct preposition *storeWordToLinkedlist(FILE *pathFile)
{
    char word[100];
    if (pathFile == NULL)
    {
        perror("Error opening file");
    }
    struct preposition *head = NULL;
    struct preposition *tail = NULL;

    while (fscanf(pathFile, "%s", word) != EOF)
    {
        char *cleaned_word = strtok(word, ".,!?;:");
        if (cleaned_word)
        {
            for (int i = 0; cleaned_word[i]; i++)
            {
                cleaned_word[i] = tolower(cleaned_word[i]);
            }

            struct preposition *newNode = createNode(cleaned_word);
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
    }
    fclose(pathFile);
    return head;
}

// compare word
void compareAndWrite(const char *fileLotr, struct preposition *head, int child_id)
{
    FILE *fp = fopen(fileLotr, "r");
    if (fp == NULL)
    {
        perror("Error opening file for comparison");
        exit(1);
    }

    char buffer[100];
    while (fscanf(fp, "%s", buffer) != EOF)
    {
        char *cleaned_word = strtok(buffer, ".,!?;:");
        if (cleaned_word)
        {
            for (int i = 0; cleaned_word[i]; i++)
            {
                cleaned_word[i] = tolower(cleaned_word[i]);
            }
            struct preposition *temp = head;
            while (temp != NULL)
            {
                if (strcmp(temp->word, cleaned_word) == 0)
                {
                    temp->count++;
                    break;
                }
                temp = temp->next;
            }
        }
    }
    fclose(fp);

    char temp_filename[50];
    sprintf(temp_filename, "child_%d_result.tmp", child_id);
    FILE *temp_fp = fopen(temp_filename, "w");
    if (temp_fp == NULL)
    {
        perror("Error creating temporary file");
        exit(1);
    }

    struct preposition *temp = head;
    while (temp != NULL)
    {
        if (temp->count > 0)
        {
            fprintf(temp_fp, "%s|%d\n", temp->word, temp->count);
        }
        temp = temp->next;
    }
    fclose(temp_fp);
    freeLinkedList(head);
    exit(0);
}

// write to csv
void writeToCsv(int num_files)
{
    struct preposition *head = NULL;
    struct preposition *tail = NULL;
    char buffer[150];

    for (int i = 1; i <= num_files; i++)
    {
        char temp_filename[50];
        sprintf(temp_filename, "child_%d_result.tmp", i);
        FILE *temp_fp = fopen(temp_filename, "r");
        if (temp_fp == NULL)
        {
            continue;
        }

        while (fgets(buffer, sizeof(buffer), temp_fp) != NULL)
        {
            char *word = strtok(buffer, "|");
            char *count_str = strtok(NULL, "\n");
            if (word && count_str)
            {
                int count = atoi(count_str);
                struct preposition *temp = head;
                bool found = false;
                while (temp != NULL)
                {
                    if (strcmp(temp->word, word) == 0)
                    {
                        temp->count += count;
                        found = true;
                        break;
                    }
                    temp = temp->next;
                }
                if (!found)
                {
                    struct preposition *newNode = createNode(word);
                    newNode->count = count;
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
            }
        }
        fclose(temp_fp);
        remove(temp_filename);
    }

    FILE *csv_fp = fopen("result.csv", "w");
    if (csv_fp == NULL)
    {
        perror("Error opening CSV file");
        return;
    }
    fprintf(csv_fp, "WORD|COUNT\n");

    struct preposition *temp = head;
    while (temp != NULL)
    {
        fprintf(csv_fp, "%s|%d\n", temp->word, temp->count);
        temp = temp->next;
    }
    fclose(csv_fp);
    freeLinkedList(head);
}

// free memory
void freeLinkedList(struct preposition *head)
{
    struct preposition *temp;
    while (head != NULL)
    {
        temp = head;
        head = head->next;
        free(temp);
    }
}

// show data in linkedlist
void showLinkedList(struct preposition *head)
{
    struct preposition *current = head;
    while (current != NULL)
    {
        printf("word: %s", current->word);
        current = current->next;
    }
}

int main()
{

    const char *fileLotr[] = {
        "/home/iu/arismonx/cos3105/lab3/file/fileLab3/lotr1.txt",
        "/home/iu/arismonx/cos3105/lab3/file/fileLab3/lotr2.txt",
        "/home/iu/arismonx/cos3105/lab3/file/fileLab3/lotr3.txt",
    };
    int num_files = 3;

    FILE *fp = fopen("/home/iu/arismonx/cos3105/lab3/file/fileLab3/preposition.txt", "r");
    if (fp == NULL)
    {
        perror("Error opening preposition.txt");
        return 1;
    }
    struct preposition *head = storeWordToLinkedlist(fp);

    for (int i = 0; i < num_files; i++)
    {
        pid_t pid = fork();

        if (pid < 0)
        {
            perror("fork() has failed during child creation");
            exit(1);
        }

        if (pid == 0)
        {
            compareAndWrite(fileLotr[i], head, i + 1);
        }
    }

    // wait child
    for (int i = 0; i < num_files; i++)
    {
        int status;
        wait(&status);
    }

    writeToCsv(num_files);
}